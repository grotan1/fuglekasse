import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../generated/protocol.dart';
import '../possible_time.dart';
import 'picture_address.dart';

/// Still pictures for visitors.
class SnapshotEndpoint extends Endpoint {
  static const _mostAtOnce = 100;

  /// Pictures from a box, newest first.
  ///
  /// [cameraId] gives those from one camera, and [onlyMotion] those taken
  /// because something moved.
  /// [within] leaves out pictures older than that. [before] gives the pictures
  /// taken earlier than one the caller already has.
  Future<List<Picture>> list(
    Session session,
    String slug, {
    required int limit,
    required bool onlyMotion,
    int? cameraId,
    Duration? within,
    DateTime? before,
  }) async {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return [];

    final snapshots = await Snapshot.db.find(
      session,
      where: (t) {
        var wanted = t.camera.birdhouseId.equals(birdhouse.id!);
        if (cameraId != null) wanted &= t.cameraId.equals(cameraId);
        if (onlyMotion) wanted &= t.motionEventId.notEquals(null);
        if (within != null) {
          wanted &= t.takenAt > possibleTimeAgo(within);
        }
        if (before != null) wanted &= t.takenAt < possibleTime(before);
        return wanted;
      },
      orderBy: (t) => t.takenAt.desc(),
      limit: min(max(limit, 1), _mostAtOnce),
      include: Snapshot.include(camera: Camera.include()),
    );
    return [for (final s in snapshots) pictureOf(session, birdhouse, s)];
  }
}
