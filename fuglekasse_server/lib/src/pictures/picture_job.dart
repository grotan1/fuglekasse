import 'package:serverpod/serverpod.dart';

import '../cameras/frame_grabber.dart';
import '../generated/protocol.dart';
import 'picture_store.dart';

/// Takes still pictures of each camera, and removes old ones.
class PictureJob {
  PictureJob(this._store, {required this.interval, required this.streamUrl});

  /// All pictures are kept this long. After that, one per hour is kept.
  static const keepAll = Duration(days: 14);

  final PictureStore _store;

  /// The time between two pictures from the same camera.
  final Duration interval;

  /// Where the server itself reads a path in MediaMTX.
  final String Function(String streamPath) streamUrl;

  /// Takes a picture from every camera that is online and due for one.
  Future<void> takeDuePictures(Session session) async {
    final cameras = await Camera.db.find(
      session,
      where: (t) => t.enabled.equals(true) & t.online.equals(true),
      orderBy: (t) => t.id,
    );
    for (final camera in cameras) {
      final newest = await Snapshot.db.findFirstRow(
        session,
        where: (t) => t.cameraId.equals(camera.id!),
        orderBy: (t) => t.takenAt.desc(),
      );
      final age = newest == null
          ? null
          : DateTime.now().difference(newest.takenAt);
      if (age != null && age < interval) continue;

      try {
        await _takePicture(session, camera);
      } on FrameException catch (error) {
        session.log(
          'No picture from camera ${camera.id}: ${error.problem.name}',
          level: LogLevel.warning,
        );
      }
    }
  }

  Future<void> _takePicture(Session session, Camera camera) async {
    final frame = await grabFrame(streamUrl(camera.streamPath));
    final snapshot = Snapshot(
      cameraId: camera.id!,
      takenAt: DateTime.now().toUtc(),
      fileKey: const Uuid().v4obj(),
    );
    await _store.save(
      snapshot,
      picture: frame.jpeg,
      thumbnail: await shrinkJpeg(frame.jpeg),
    );
    try {
      await Snapshot.db.insertRow(session, snapshot);
    } catch (_) {
      // For example because the camera was just removed.
      await _store.delete(snapshot);
      rethrow;
    }
  }

  /// Thins out old pictures.
  Future<void> removeOldPictures(Session session, {DateTime? now}) async {
    final cutoff = (now ?? DateTime.now()).toUtc().subtract(keepAll);
    final surplus = await session.db.unsafeQuery(
      '''
      SELECT id FROM (
        SELECT id, row_number() OVER (
          PARTITION BY "cameraId", date_trunc('hour', "takenAt")
          ORDER BY "takenAt"
        ) AS place
        FROM snapshot WHERE "takenAt" < @cutoff
      ) AS old WHERE place > 1
      ''',
      parameters: QueryParameters.named({'cutoff': cutoff}),
    );
    final ids = {for (final row in surplus) row.first as int};
    if (ids.isEmpty) return;

    final removed = await Snapshot.db.deleteWhere(
      session,
      where: (t) => t.id.inSet(ids),
    );
    for (final snapshot in removed) {
      await _store.delete(snapshot);
    }
  }
}
