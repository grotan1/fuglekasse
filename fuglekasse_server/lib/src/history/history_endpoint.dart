import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../generated/protocol.dart';
import '../pictures/picture_address.dart';
import '../pictures/picture_store.dart';
import '../settings/settings_store.dart';
import 'activity.dart';

/// Earlier days in a box, for visitors.
class HistoryEndpoint extends Endpoint {
  /// A day is 25 hours when summer time ends.
  static const _longestDay = Duration(hours: 25);

  /// The time-lapse has at most one picture from each of these. Movement can
  /// give many more, and then time would seem to slow down.
  static const _frameInterval = Duration(minutes: 5);

  /// What happened between [from] and [to], which are a day where the visitor
  /// is. Without [cameraId], or if that camera has nothing from the day, the
  /// first one that has is used. Null if the caller may not see the box, or if
  /// this is turned off for it.
  Future<DayHistory?> day(
    Session session,
    String slug, {
    required DateTime from,
    required DateTime to,
    int? cameraId,
  }) async {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null || !birdhouse.showDayByDay) return null;
    final start = from.toUtc();
    final latest = start.add(_longestDay);
    final end = to.isAfter(latest) ? latest : to.toUtc();

    final cameras = <Camera>[];
    for (final camera in await Camera.db.find(
      session,
      where: (t) => t.birdhouseId.equals(birdhouse.id!),
      orderBy: (t) => t.id,
    )) {
      if (await _hasSomething(session, camera.id!, start, end)) {
        cameras.add(camera);
      }
    }
    final camera =
        cameras.where((c) => c.id == cameraId).firstOrNull ??
        cameras.firstOrNull;
    if (camera == null) {
      return DayHistory(
        cameras: [],
        hours: [],
        watchedMovement: false,
        frames: [],
      );
    }

    final snapshots = await Snapshot.db.find(
      session,
      where: (t) => _taken(t, camera.id!, start, end),
      orderBy: (t) => t.takenAt,
    );
    final events = await MotionEvent.db.find(
      session,
      where: (t) => _moved(t, camera.id!, start, end),
    );
    final now = DateTime.now().toUtc();
    return DayHistory(
      cameras: [for (final c in cameras) DayCamera(id: c.id!, name: c.name)],
      cameraId: camera.id,
      hours: _withoutUnknown(
        minutesWithMovement(events, from: start, to: end, now: now),
        snapshots,
        start: start,
        now: now,
        regularPictures: switch (await loadSettings(session)) {
          AppSettings(:final pictureIntervalMinutes) =>
            pictureIntervalMinutes > 0 && pictureIntervalMinutes <= 60,
        },
      ),
      watchedMovement: camera.motionEnabled || events.isNotEmpty,
      frames: [
        for (final snapshot in _spread(snapshots, start))
          TimeLapseFrame(
            takenAt: snapshot.takenAt,
            url: pictureAddress(session, snapshot, PictureSize.medium),
          ),
      ],
    );
  }

  /// Replaces hours that nothing is known about with null, and leaves out those
  /// that have not come yet.
  static List<int?> _withoutUnknown(
    List<int> hours,
    List<Snapshot> snapshots, {
    required DateTime start,
    required DateTime now,
    required bool regularPictures,
  }) {
    final withPictures = {
      for (final s in snapshots) s.takenAt.difference(start).inHours,
    };
    // Without regular pictures, an hour without any was only a quiet one. The
    // same goes for a day so old that the pictures have been removed.
    final known = !regularPictures || snapshots.isEmpty;
    final sinceStart = now.difference(start);
    final result = <int?>[
      for (final (hour, minutes) in hours.indexed)
        if (Duration(hours: hour) < sinceStart)
          known || minutes > 0 || withPictures.contains(hour) ? minutes : null,
    ];
    // The hour that has just begun may not have a picture yet.
    final isToday = result.length == sinceStart.inHours + 1;
    if (isToday && result.isNotEmpty && result.last == null) {
      result.removeLast();
    }
    return result;
  }

  /// The first picture of each interval.
  static Iterable<Snapshot> _spread(
    List<Snapshot> snapshots,
    DateTime start,
  ) sync* {
    int? last;
    for (final snapshot in snapshots) {
      final interval =
          snapshot.takenAt.difference(start).inSeconds ~/
          _frameInterval.inSeconds;
      if (interval != last) yield snapshot;
      last = interval;
    }
  }

  static Future<bool> _hasSomething(
    Session session,
    int cameraId,
    DateTime start,
    DateTime end,
  ) async =>
      await Snapshot.db.findFirstRow(
            session,
            where: (t) => _taken(t, cameraId, start, end),
          ) !=
          null ||
      await MotionEvent.db.findFirstRow(
            session,
            where: (t) => _moved(t, cameraId, start, end),
          ) !=
          null;

  static Expression _taken(
    SnapshotTable t,
    int cameraId,
    DateTime start,
    DateTime end,
  ) => t.cameraId.equals(cameraId) & (t.takenAt >= start) & (t.takenAt < end);

  /// Movement that began the day before can go on into this one. Looking only
  /// one day back keeps this fast when there are years of it.
  static Expression _moved(
    MotionEventTable t,
    int cameraId,
    DateTime start,
    DateTime end,
  ) =>
      t.cameraId.equals(cameraId) &
      (t.startedAt >= start.subtract(const Duration(days: 1))) &
      (t.startedAt < end) &
      (t.endedAt.equals(null) | (t.endedAt >= start));
}
