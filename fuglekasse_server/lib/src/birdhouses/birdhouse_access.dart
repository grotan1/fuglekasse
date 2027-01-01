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
  static Future<Birdhouse?> findVisible(Session session, String slug) async {
    if (!_canBeStored(slug)) return null;
    return Birdhouse.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(slug) & _visible(t),
    );
  }

  /// The still picture with this key, or null if the caller may not see it.
  static Future<Snapshot?> findVisibleSnapshot(
    Session session,
    UuidValue fileKey,
  ) => Snapshot.db.findFirstRow(
    session,
    where: (t) => t.fileKey.equals(fileKey) & _visible(t.camera.birdhouse),
  );

  /// The video clip with this key, or null if the caller may not see it.
  static Future<Clip?> findVisibleClip(Session session, UuidValue fileKey) =>
      Clip.db.findFirstRow(
        session,
        where: (t) => t.fileKey.equals(fileKey) & _visible(t.camera.birdhouse),
      );

  /// Whether the caller may watch this path in MediaMTX.
  static Future<bool> mayWatch(Session session, String streamPath) async {
    if (!_canBeStored(streamPath)) return false;
    final camera = await Camera.db.findFirstRow(
      session,
      where: (t) =>
          t.streamPath.equals(streamPath) &
          t.enabled.equals(true) &
          _visible(t.birdhouse),
    );
    return camera != null;
  }

  /// PostgreSQL fails on text with a zero character in it.
  static bool _canBeStored(String text) => !text.contains('\x00');

  static Expression _visible(BirdhouseTable t) =>
      t.visibility.equals(BirdhouseVisibility.public);
}

/// The cameras of a box that are not paused, the oldest first.
Future<List<Camera>> camerasInUse(Session session, int birdhouseId) =>
    Camera.db.find(
      session,
      where: (t) => t.birdhouseId.equals(birdhouseId) & t.enabled.equals(true),
      orderBy: (t) => t.id,
    );
