import 'package:serverpod/serverpod.dart';

import '../birdhouses/status_hub.dart';
import '../cameras/frame_grabber.dart';
import '../diary/diary.dart';
import '../generated/protocol.dart';
import 'delete_pictures.dart';
import 'picture_store.dart';
import 'save_picture.dart';

/// Takes still pictures of each camera, and removes old ones.
class PictureJob {
  PictureJob(this._store, this._statusHub, {required this.streamUrl});

  final PictureStore _store;
  final StatusHub _statusHub;

  /// Where the server itself reads a path in MediaMTX.
  final String Function(String streamPath) streamUrl;

  /// Takes a picture from every camera that is online and due for one. Those
  /// taken because of movement come in addition.
  Future<void> takeDuePictures(Session session) async {
    final cameras = await Camera.db.find(
      session,
      where: (t) =>
          t.enabled.equals(true) &
          t.online.equals(true) &
          (t.birdhouse.pictureIntervalMinutes > 0),
      orderBy: (t) => t.id,
      include: Camera.include(birdhouse: Birdhouse.include()),
    );
    for (final camera in cameras) {
      final interval = Duration(
        minutes: camera.birdhouse!.pictureIntervalMinutes,
      );
      final newest = await Snapshot.db.findFirstRow(
        session,
        where: (t) =>
            t.cameraId.equals(camera.id!) & t.motionEventId.equals(null),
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
    await savePicture(
      session,
      _store,
      cameraId: camera.id!,
      jpeg: frame.jpeg,
      takenAt: DateTime.now(),
    );
  }

  /// Removes the pictures that are too old for their box, but never those in its
  /// diary.
  Future<void> removeOldPictures(Session session, {DateTime? now}) async {
    final time = (now ?? DateTime.now()).toUtc();
    for (final box in await Birdhouse.db.find(session)) {
      await _removeOldFrom(session, box, time);
    }
  }

  Future<void> _removeOldFrom(
    Session session,
    Birdhouse box,
    DateTime time,
  ) async {
    final kept = (await keptForDiary(session, box.id!)).snapshots;
    final thinOut = time.subtract(Duration(days: box.keepAllDays));
    if (box.keepHourlyDays case final days?) {
      final tooOld = thinOut.subtract(Duration(days: days));
      await _remove(
        session,
        (t) =>
            t.camera.birdhouseId.equals(box.id!) &
            (t.takenAt < tooOld) &
            t.id.notInSet(kept),
      );
    }

    final surplus = await session.db.unsafeQuery(
      '''
      SELECT id FROM (
        SELECT id, row_number() OVER (
          PARTITION BY "cameraId", date_trunc('hour', "takenAt")
          ORDER BY "takenAt"
        ) AS place
        FROM snapshot WHERE "takenAt" < @thinOut AND "cameraId" IN (
          SELECT id FROM camera WHERE "birdhouseId" = @box
        )
      ) AS old WHERE place > 1
      ''',
      parameters: QueryParameters.named({
        'thinOut': thinOut,
        'box': box.id!,
      }),
    );
    final ids = {for (final row in surplus) row.first as int}..removeAll(kept);
    if (ids.isNotEmpty) await _remove(session, (t) => t.id.inSet(ids));
  }

  /// The same for clips.
  Future<void> removeOldClips(Session session, {DateTime? now}) async {
    final time = (now ?? DateTime.now()).toUtc();
    final cameras = await Camera.db.find(
      session,
      include: Camera.include(birdhouse: Birdhouse.include()),
    );
    for (final camera in cameras) {
      final kept = (await keptForDiary(session, camera.birdhouseId)).clips;
      final tooOld = time.subtract(
        Duration(days: camera.birdhouse!.keepClipsDays),
      );
      await deleteClips(
        session,
        _store,
        _statusHub,
        (t) =>
            t.cameraId.equals(camera.id!) &
            (t.startedAt < tooOld) &
            t.id.notInSet(kept),
      );
    }
  }

  Future<void> _remove(
    Session session,
    WhereExpressionBuilder<SnapshotTable> where,
  ) => deletePictures(session, _store, _statusHub, where);
}
