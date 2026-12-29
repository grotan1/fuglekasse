import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../cameras/frame_grabber.dart';
import '../generated/protocol.dart';
import 'picture_store.dart';

/// Stores a picture with its thumbnail. [motionEventId] is set when it was
/// taken because something moved.
Future<void> savePicture(
  Session session,
  PictureStore store, {
  required int cameraId,
  required Uint8List jpeg,
  required DateTime takenAt,
  int? motionEventId,
}) async {
  final snapshot = Snapshot(
    cameraId: cameraId,
    takenAt: takenAt.toUtc(),
    fileKey: const Uuid().v4obj(),
    motionEventId: motionEventId,
  );
  await store.save(
    snapshot,
    picture: jpeg,
    thumbnail: await shrinkJpeg(jpeg),
  );
  try {
    await Snapshot.db.insertRow(session, snapshot);
  } catch (_) {
    // For example because the camera was just removed.
    await store.delete(snapshot);
    rethrow;
  }
}
