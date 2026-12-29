import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// The one place that decides which bird boxes a visitor may see.
///
/// Everything that shows a box, its pictures or its video must go through
/// here. Until there are accounts for visitors, only public boxes are visible.
abstract final class BirdhouseAccess {
  static Future<List<Birdhouse>> listVisible(Session session) =>
      Birdhouse.db.find(
        session,
        where: _visible,
        orderBy: (t) => t.name,
      );

  /// Returns null both when the box does not exist and when the caller may not
  /// see it, so that private boxes are not revealed.
  static Future<Birdhouse?> findVisible(Session session, String slug) =>
      Birdhouse.db.findFirstRow(
        session,
        where: (t) => t.slug.equals(slug) & _visible(t),
      );

  /// The still picture with this key, or null if the caller may not see it.
  static Future<Snapshot?> findVisibleSnapshot(
    Session session,
    UuidValue fileKey,
  ) => Snapshot.db.findFirstRow(
    session,
    where: (t) => t.fileKey.equals(fileKey) & _visible(t.camera.birdhouse),
  );

  /// Whether the caller may watch this path in MediaMTX.
  static Future<bool> mayWatch(Session session, String streamPath) async {
    final camera = await Camera.db.findFirstRow(
      session,
      where: (t) =>
          t.streamPath.equals(streamPath) &
          t.enabled.equals(true) &
          _visible(t.birdhouse),
    );
    return camera != null;
  }

  static Expression _visible(BirdhouseTable t) =>
      t.visibility.equals(BirdhouseVisibility.public);
}

/// The camera that visitors see: the first one that is not paused.
Future<Camera?> cameraInUse(Session session, int birdhouseId) =>
    Camera.db.findFirstRow(
      session,
      where: (t) => t.birdhouseId.equals(birdhouseId) & t.enabled.equals(true),
      orderBy: (t) => t.id,
    );
