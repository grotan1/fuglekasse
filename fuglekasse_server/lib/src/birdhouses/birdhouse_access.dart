import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'private_address.dart';

/// The one place that decides which bird boxes someone may see.
///
/// Everything that shows a box, its pictures or its video must go through
/// here. Everyone sees the public boxes, and the admin sees the private too.
///
/// Files and video are fetched without telling who is signed in. For a private
/// box, `access` from the address shows that the admin was given it.
abstract final class BirdhouseAccess {
  static Future<List<Birdhouse>> listVisible(Session session) =>
      Birdhouse.db.find(
        session,
        where: (t) => _visible(t, all: _isAdmin(session)),
        orderBy: (t) => t.name,
      );

  /// Returns null both when the box does not exist and when the caller may not
  /// see it, so that private boxes are not revealed.
  static Future<Birdhouse?> findVisible(Session session, String slug) async {
    if (!_canBeStored(slug)) return null;
    return Birdhouse.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(slug) & _visible(t, all: _isAdmin(session)),
    );
  }

  /// The still picture with this key, or null if the caller may not see it.
  static Future<Snapshot?> findVisibleSnapshot(
    Session session,
    UuidValue fileKey, {
    String? access,
  }) async {
    final all = await givesAccess(session, access, pictureName(fileKey));
    return Snapshot.db.findFirstRow(
      session,
      where: (t) =>
          t.fileKey.equals(fileKey) & _visible(t.camera.birdhouse, all: all),
    );
  }

  /// The video clip with this key, or null if the caller may not see it.
  static Future<Clip?> findVisibleClip(
    Session session,
    UuidValue fileKey, {
    String? access,
  }) async {
    final all = await givesAccess(session, access, clipName(fileKey));
    return Clip.db.findFirstRow(
      session,
      where: (t) =>
          t.fileKey.equals(fileKey) & _visible(t.camera.birdhouse, all: all),
    );
  }

  /// Whether the caller may watch this path in MediaMTX.
  static Future<bool> mayWatch(
    Session session,
    String streamPath, {
    String? access,
  }) async {
    if (!_canBeStored(streamPath)) return false;
    final all = await givesAccess(session, access, streamName(streamPath));
    final camera = await Camera.db.findFirstRow(
      session,
      where: (t) =>
          t.streamPath.equals(streamPath) &
          t.enabled.equals(true) &
          _visible(t.birdhouse, all: all),
    );
    return camera != null;
  }

  /// PostgreSQL fails on text with a zero character in it.
  static bool _canBeStored(String text) => !text.contains('\x00');

  static bool _isAdmin(Session session) =>
      session.authenticated?.scopes.contains(Scope.admin) ?? false;

  static Expression _visible(BirdhouseTable t, {required bool all}) => all
      ? Constant.bool(true)
      : t.visibility.equals(BirdhouseVisibility.public);
}

/// The cameras of a box that are not paused, the oldest first.
Future<List<Camera>> camerasInUse(Session session, int birdhouseId) =>
    Camera.db.find(
      session,
      where: (t) => t.birdhouseId.equals(birdhouseId) & t.enabled.equals(true),
      orderBy: (t) => t.id,
    );
