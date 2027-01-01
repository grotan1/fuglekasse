import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../cameras/ffmpeg.dart';
import '../pictures/picture_store.dart';
import 'clip_cutter.dart';
import 'mp4_splitter.dart';

/// A clip that has been recorded, but cannot be shown yet.
typedef Recording = ({
  UuidValue key,
  File file,
  Uint8List picture,
  DateTime startedAt,
});

/// Records clips from one camera when something moves.
///
/// The video is copied as it is, which needs very little of the processor. The
/// last seconds are kept in memory, so that a clip can start before the movement
/// does, and nothing is written to the disk until then.
class ClipRecorder {
  ClipRecorder(
    this._store, {
    required this.cameraId,
    required this.streamUrl,
    required this.onRecorded,
    required this.onFailed,
  });

  final PictureStore _store;
  final int cameraId;
  final String streamUrl;

  /// Gets each clip, and must delete its file.
  final void Function(Recording recording) onRecorded;
  final void Function(Object error, StackTrace stackTrace) onFailed;

  ClipCutter? _cutter;
  var _leaveFree = 0;
  Process? _process;
  Future<void>? _running;
  Uint8List? _header;
  _OpenRecording? _open;

  /// Completes when the last clip has been handed over.
  Future<void> _finished = Future.value();

  /// Turns recording on, or off without [rules]. Clips are not recorded when
  /// the disk has less than [leaveFree] bytes left. Also starts again after the
  /// video was lost, so this must be called regularly.
  void configure(ClipRules? rules, {required int leaveFree}) {
    _leaveFree = leaveFree;
    if (rules == null) {
      _cutter = null;
      _process?.kill();
      _finish();
      return;
    }
    (_cutter ??= ClipCutter(rules)).rules = rules;
    _running ??= _run().whenComplete(() => _running = null);
  }

  /// Call this for each movement, with a picture of it. Returns whether it
  /// started a new clip.
  bool onMovement(DateTime time, Uint8List picture) {
    final cutter = _cutter;
    final header = _header;
    if (cutter == null || header == null) return false;
    final parts = cutter.onMovement(time);
    if (parts == null) return false;
    _open = _OpenRecording(
      picture,
      startedAt: cutter.from!,
      create: (key) async => await _store.freeBytes() < _leaveFree
          ? null
          : await _store.newRecording(cameraId, key),
    )..write([header, ...parts]);
    return true;
  }

  /// Uses a better picture for the clip that is being recorded, if any.
  void replacePicture(Uint8List picture) => _open?.picture = picture;

  /// Saves the clip that is being recorded, and stops.
  Future<void> stop() async {
    configure(null, leaveFree: _leaveFree);
    await _running;
    await _finished;
  }

  Future<void> _run() async {
    try {
      final process = _process = await startFfmpeg(
        streamUrl,
        onlyVideo: true,
        output: [
          '-map', '0:v:0', '-c', 'copy', '-f', 'mp4',
          // In parts that each start with a whole picture, see [Mp4Splitter].
          '-movflags', '+frag_keyframe+empty_moov+default_base_moof', 'pipe:1',
        ],
      );
      // Turned off while it started.
      if (_cutter == null) process.kill();
      // Not logged, because it can show the address with the password.
      unawaited(process.stderr.drain<void>());
      await process.stdout.transform(const Mp4Splitter()).forEach(_onPart);
      await process.exitCode;
    } on ProcessException {
      // Tries again the next time, like when the video is lost.
    } on FormatException {
      _process?.kill();
    } finally {
      _process = null;
      _header = null;
      _finish();
      _cutter?.onLost();
    }
  }

  void _onPart(Mp4Part part) {
    final cutter = _cutter;
    if (cutter == null) return;
    if (part.isHeader) {
      _header = part.bytes;
    } else if (cutter.onVideo(DateTime.now(), part.bytes)) {
      _open?.write([part.bytes]);
      if (!cutter.isRecording) _finish();
    }
  }

  void _finish() {
    final open = _open;
    _open = null;
    if (open != null) _finished = _handOver(open);
  }

  Future<void> _handOver(_OpenRecording open) async {
    try {
      await open.written;
      final file = open.file;
      if (file == null) return;
      onRecorded((
        key: open.key,
        file: file,
        picture: open.picture,
        startedAt: open.startedAt,
      ));
    } catch (error, stackTrace) {
      // For example because the disk is full.
      if (open.file case final file?) await PictureStore.deleteFile(file);
      onFailed(error, stackTrace);
    }
  }
}

/// A clip that is being written to the disk.
class _OpenRecording {
  _OpenRecording(
    this.picture, {
    required this.startedAt,
    required Future<File?> Function(UuidValue key) create,
  }) {
    _then(() async => file = await create(key));
  }

  final key = const Uuid().v4obj();
  Uint8List picture;
  final DateTime startedAt;

  /// Null if there is not enough space left.
  File? file;

  /// Completes when all so far is on the disk, or with the first error.
  Future<void> get written => _written;
  Future<void> _written = Future.value();

  void write(List<Uint8List> parts) => _then(() async {
    for (final part in parts) {
      await file?.writeAsBytes(part, mode: FileMode.append);
    }
  });

  void _then(Future<void> Function() work) =>
      // An error is kept until someone asks for [written].
      _written = _written.then((_) => work())..ignore();
}
