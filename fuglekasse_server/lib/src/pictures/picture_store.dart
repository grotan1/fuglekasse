import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Keeps the picture files on disk, one folder for each camera.
class PictureStore {
  PictureStore(this._directory);

  final Directory _directory;

  Future<void> save(
    Snapshot snapshot, {
    required Uint8List picture,
    required Uint8List thumbnail,
  }) async {
    await _folder(snapshot.cameraId).create(recursive: true);
    await file(snapshot).writeAsBytes(picture);
    await file(snapshot, thumbnail: true).writeAsBytes(thumbnail);
  }

  File file(Snapshot snapshot, {bool thumbnail = false}) => File(
    p.join(
      _folder(snapshot.cameraId).path,
      pictureFileName(snapshot.fileKey, thumbnail: thumbnail),
    ),
  );

  Future<void> delete(Snapshot snapshot) async {
    for (final thumbnail in [false, true]) {
      final picture = file(snapshot, thumbnail: thumbnail);
      if (await picture.exists()) await picture.delete();
    }
  }

  Future<void> deleteCamera(int cameraId) async {
    final folder = _folder(cameraId);
    if (await folder.exists()) await folder.delete(recursive: true);
  }

  Directory _folder(int cameraId) =>
      Directory(p.join(_directory.path, '$cameraId'));
}

String pictureFileName(UuidValue fileKey, {bool thumbnail = false}) =>
    '$fileKey${thumbnail ? '-small' : ''}.jpg';
