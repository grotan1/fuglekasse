import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// The sizes each picture is saved in.
enum PictureSize {
  full(''),

  /// For time-lapses, which show many pictures in a short time.
  medium('-medium'),

  /// For lists.
  small('-small');

  const PictureSize(this.ending);

  /// What the file name has after the key.
  final String ending;
}

/// Keeps the files with pictures and video clips on disk, one folder for each
/// camera.
///
/// The admin can choose a folder that also has other things in it, so only
/// files that look like our own pictures are counted, moved or deleted.
class PictureStore {
  PictureStore(Directory defaultFolder)
    : defaultFolder = p.normalize(defaultFolder.absolute.path);

  static final _cameraFolderName = RegExp(r'^\d+$');
  static final _pictureName = RegExp(
    '^$_key((-medium|-small)?\\.jpg|\\.mp4)\$',
  );

  /// Clips that are being recorded, and copies that are being made.
  static final _unfinishedName = RegExp(
    '^$_key(\\.clip|(-medium|-small)?\\.jpg\\.part|\\.mp4\\.part)\$',
  );
  static const _key = '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}';

  /// Used when the admin has not chosen a folder.
  final String defaultFolder;

  late String _folder = defaultFolder;

  /// The folder used before, while pictures are being moved out of it.
  String? _movingFrom;

  bool get isMoving => _movingFrom != null;

  String folderOf(AppSettings settings) =>
      settings.pictureFolder ?? defaultFolder;

  /// Starts using the folder in [settings].
  Future<void> use(AppSettings settings) async {
    _folder = folderOf(settings);
    _movingFrom = settings.movingPicturesFrom;
    if (_folder == defaultFolder) {
      await Directory(_folder).create(recursive: true);
    }
  }

  Future<void> save(
    Snapshot snapshot, {
    required Uint8List picture,
    required Uint8List medium,
    required Uint8List thumbnail,
  }) async {
    final Snapshot(:cameraId, :fileKey) = snapshot;
    final folder = await _createCameraFolder(cameraId);
    for (final (size, bytes) in [
      (PictureSize.full, picture),
      (PictureSize.medium, medium),
      (PictureSize.small, thumbnail),
    ]) {
      await _file(folder, pictureFileName(fileKey, size)).writeAsBytes(bytes);
    }
  }

  /// A file to record a clip in. It is not seen as a clip until [saveClip].
  Future<File> newRecording(int cameraId, UuidValue key) async =>
      _file(await _createCameraFolder(cameraId), '$key.clip');

  /// [makeVideo] must write the video to the file it gets.
  Future<void> saveClip(
    Clip clip, {
    required Future<void> Function(File target) makeVideo,
    required Uint8List picture,
    required Uint8List thumbnail,
  }) async {
    final Clip(:cameraId, :fileKey) = clip;
    final folder = await _createCameraFolder(cameraId);
    final video = _file(folder, clipFileName(fileKey));
    final unfinished = File('${video.path}.part');
    try {
      await makeVideo(unfinished);
      await unfinished.rename(video.path);
    } catch (_) {
      await deleteFile(unfinished);
      rethrow;
    }
    for (final (size, bytes) in [
      (PictureSize.medium, picture),
      (PictureSize.small, thumbnail),
    ]) {
      await _file(folder, pictureFileName(fileKey, size)).writeAsBytes(bytes);
    }
  }

  /// Fails if the folder for all pictures is missing. It is probably a disk that
  /// is not mounted, and then the files must not end up somewhere else.
  Future<Directory> _createCameraFolder(int cameraId) =>
      _cameraFolder(_folder, cameraId).create();

  /// The picture, or null if the file does not exist.
  Future<Uint8List?> read(
    Snapshot snapshot, {
    PictureSize size = PictureSize.full,
  }) => _read(snapshot.cameraId, pictureFileName(snapshot.fileKey, size));

  /// The picture of a clip, or null if the file does not exist.
  Future<Uint8List?> readClipPicture(Clip clip, PictureSize size) =>
      _read(clip.cameraId, pictureFileName(clip.fileKey, size));

  Future<Uint8List?> _read(int cameraId, String name) async {
    for (final file in _places(cameraId, name)) {
      try {
        return await file.readAsBytes();
      } on PathNotFoundException {
        continue;
      }
    }
    return null;
  }

  /// The video of a clip, or null if the file does not exist.
  Future<File?> findClip(Clip clip) async {
    for (final file in _places(clip.cameraId, clipFileName(clip.fileKey))) {
      if (await file.exists()) return file;
    }
    return null;
  }

  /// Where a file can be. The last look finds one that was moved in the
  /// meantime.
  Iterable<File> _places(int cameraId, String name) sync* {
    for (final folder in [_folder, ?_movingFrom, _folder]) {
      yield _file(_cameraFolder(folder, cameraId), name);
    }
  }

  Future<void> delete(Snapshot snapshot) =>
      _deleteFiles(snapshot.cameraId, snapshot.fileKey);

  Future<void> deleteClip(Clip clip) =>
      _deleteFiles(clip.cameraId, clip.fileKey);

  Future<void> _deleteFiles(int cameraId, UuidValue key) async {
    for (final folder in [?_movingFrom, _folder]) {
      final cameraFolder = _cameraFolder(folder, cameraId);
      await deleteFile(_file(cameraFolder, clipFileName(key)));
      for (final size in PictureSize.values) {
        await deleteFile(_file(cameraFolder, pictureFileName(key, size)));
      }
    }
  }

  Future<void> deleteCamera(int cameraId) async {
    for (final folder in [?_movingFrom, _folder]) {
      final cameraFolder = _cameraFolder(folder, cameraId);
      await for (final picture in _picturesIn(cameraFolder)) {
        await deleteFile(picture);
      }
      await _deleteIfEmpty(cameraFolder);
    }
  }

  /// Removes what was left when the server stopped in the middle of something.
  Future<void> removeUnfinished({DateTime? now}) async {
    // Newer ones can be in use. A clip takes a minute or two.
    final old = (now ?? DateTime.now()).subtract(const Duration(hours: 1));
    for (final folder in [?_movingFrom, _folder]) {
      await for (final cameraFolder in _cameraFolders(folder)) {
        await for (final file in _filesIn(cameraFolder, _unfinishedName)) {
          final stat = await file.stat();
          final exists = stat.type != FileSystemEntityType.notFound;
          if (exists && stat.modified.isBefore(old)) {
            await deleteFile(file);
          }
        }
      }
    }
  }

  /// How much space all pictures and clips use.
  Future<int> usedBytes() async {
    var bytes = 0;
    for (final folder in [_folder, ?_movingFrom]) {
      await for (final cameraFolder in _cameraFolders(folder)) {
        await for (final picture in _picturesIn(cameraFolder)) {
          // A picture can be removed at any time, and then has size -1.
          bytes += max(0, (await picture.stat()).size);
        }
      }
    }
    return bytes;
  }

  /// How much space is left on the disk that new pictures are saved on. Throws if
  /// it cannot be found out, for example when the folder is missing.
  Future<int> freeBytes() async {
    final result = await Process.run('df', ['-P', '-k', _folder]);
    // The first line has the names of the columns, and the fourth is what is left.
    final lines = '${result.stdout}'.trim().split('\n');
    final columns = lines.last.split(RegExp(r'\s+'));
    final kilobytes = lines.length == 2 && columns.length >= 6
        ? int.tryParse(columns[3])
        : null;
    if (result.exitCode != 0 || kilobytes == null) {
      throw FileSystemException('Cannot see how much space is left', _folder);
    }
    return kilobytes * 1024;
  }

  /// Moves all pictures from the folder used before. If it is interrupted, it
  /// can be done again.
  Future<void> moveRemaining() async {
    final from = _movingFrom;
    if (from == null) return;
    // Looks again until nothing is left, since a picture may have been on its
    // way into the old folder.
    var found = true;
    while (found) {
      found = false;
      await for (final cameraFolder in _cameraFolders(from)) {
        await for (final picture in _picturesIn(cameraFolder)) {
          found = true;
          await _move(picture);
        }
        await _deleteIfEmpty(cameraFolder);
      }
    }
  }

  /// Copies first, since the folders can be on different disks.
  Future<void> _move(File picture) async {
    final target = File(
      p.join(
        _folder,
        p.basename(picture.parent.path),
        p.basename(picture.path),
      ),
    );
    await target.parent.create();
    final unfinished = File('${target.path}.part');
    try {
      await picture.copy(unfinished.path);
    } on PathNotFoundException {
      return;
    }
    await unfinished.rename(target.path);
    // If someone deleted the picture meanwhile, the copy must go too.
    if (!await deleteFile(picture)) await deleteFile(target);
  }

  /// Checks that pictures can be saved in [folder]. Returns whether it is the
  /// same place as [other], which can have another path, such as a link.
  static Future<bool> checkFolder(String folder, {String? other}) async {
    if (!await Directory(folder).exists()) {
      throw InvalidInputException(
        problem: InputProblem.folderNotFound,
        value: folder,
      );
    }
    final name = '.fuglekasse-${const Uuid().v4()}';
    final probe = File(p.join(folder, name));
    try {
      await probe.writeAsString('');
      return other != null && await File(p.join(other, name)).exists();
    } on FileSystemException {
      throw InvalidInputException(
        problem: InputProblem.folderNotWritable,
        value: folder,
      );
    } finally {
      await deleteFile(probe);
    }
  }

  static Stream<Directory> _cameraFolders(String folder) async* {
    final directory = Directory(folder);
    if (!await directory.exists()) return;
    await for (final entry in directory.list()) {
      if (entry is Directory &&
          _cameraFolderName.hasMatch(p.basename(entry.path))) {
        yield entry;
      }
    }
  }

  static Stream<File> _picturesIn(Directory cameraFolder) =>
      _filesIn(cameraFolder, _pictureName);

  static Stream<File> _filesIn(Directory cameraFolder, RegExp name) async* {
    if (!await cameraFolder.exists()) return;
    await for (final entry in cameraFolder.list()) {
      if (entry is File && name.hasMatch(p.basename(entry.path))) {
        yield entry;
      }
    }
  }

  /// Returns false if the file was already gone.
  static Future<bool> deleteFile(File file) async {
    try {
      await file.delete();
      return true;
    } on PathNotFoundException {
      return false;
    }
  }

  static Future<void> _deleteIfEmpty(Directory directory) async {
    try {
      await directory.delete();
    } on FileSystemException {
      // It is missing, or has something else in it.
    }
  }

  static File _file(Directory cameraFolder, String name) =>
      File(p.join(cameraFolder.path, name));

  static Directory _cameraFolder(String folder, int cameraId) =>
      Directory(p.join(folder, '$cameraId'));
}

String pictureFileName(UuidValue fileKey, PictureSize size) =>
    '$fileKey${size.ending}.jpg';

String clipFileName(UuidValue fileKey) => '$fileKey.mp4';
