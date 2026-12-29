import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../birdhouses/status_hub.dart';
import '../generated/protocol.dart';
import 'camera_passwords.dart';
import 'camera_source.dart';
import 'media_mtx.dart';
import 'silent_video.dart';

/// Makes MediaMTX get video from the cameras that are in the database, and keeps
/// track of which of them are sending it.
///
/// MediaMTX forgets cameras when it restarts, so this must run regularly.
class CameraMonitor {
  CameraMonitor(
    this._mediaMtx,
    this._passwords,
    this._statusHub,
    this._silentVideo,
  );

  /// A camera that has sent nothing for this long is offline. A check every
  /// 10 seconds then finds a camera without power within 20 seconds.
  static const _silence = Duration(seconds: 8);

  final MediaMtx _mediaMtx;
  final CameraPasswords _passwords;
  final StatusHub _statusHub;
  final SilentVideo _silentVideo;

  /// Whether MediaMTX answered at the last check.
  bool get videoServerOnline => _videoServerOnline;
  var _videoServerOnline = false;

  /// What MediaMTX was last told to read for each path. It hides usernames and
  /// passwords in its answers, so it cannot be asked whether they are right.
  final _sent = <String, String>{};

  /// How much each camera had sent, and when that last changed.
  var _received = <String, ({int bytes, DateTime at})>{};

  Future<void> check(Session session, {DateTime? now}) async {
    final time = (now ?? DateTime.now()).toUtc();
    final cameras = await Camera.db.find(session, orderBy: (t) => t.id);
    try {
      await _syncPaths(session, cameras.where((c) => c.enabled));
      _received = {
        for (final MapEntry(key: path, value: bytes)
            in (await _mediaMtx.receivedBytes()).entries)
          path: _received[path]?.bytes == bytes
              ? _received[path]!
              : (bytes: bytes, at: time),
      };
      _videoServerOnline = true;
    } catch (error) {
      if (_videoServerOnline) {
        session.log(
          'The video server does not work as expected',
          level: LogLevel.error,
          exception: error,
        );
      }
      _videoServerOnline = false;
      _received = {};
    }

    for (final camera in cameras) {
      // MediaMTX can keep a connection for long after a camera lost power, so
      // what counts is whether video still arrives.
      final lastVideo = _received[camera.streamPath]?.at;
      final isOnline =
          camera.enabled &&
          lastVideo != null &&
          time.difference(lastVideo) < _silence;
      if (isOnline || camera.online) {
        camera.online = isOnline;
        if (isOnline) camera.lastSeenAt = lastVideo;
        await Camera.db.updateRow(
          session,
          camera,
          // Only these, so that a change by the admin is not overwritten.
          columns: (t) => [t.online, t.lastSeenAt],
        );
      }
    }
    for (final box in await BirdhouseAccess.listVisible(session)) {
      _statusHub.update(
        box.id!,
        cameras.where((c) => c.enabled && c.birdhouseId == box.id).firstOrNull,
      );
    }
  }

  /// The database decides. Paths that are not there are removed.
  Future<void> _syncPaths(Session session, Iterable<Camera> cameras) async {
    final wanted = <String, String>{};
    final silent = <String, String>{};
    for (final camera in cameras) {
      try {
        final source = sourceWithLogin(camera, _passwords);
        if (camera.soundEnabled) {
          wanted[camera.streamPath] = source;
        } else {
          wanted[camera.streamPath] = MediaMtx.sentByServer;
          silent[camera.streamPath] = source;
        }
      } catch (_) {
        // One unreadable password must not stop the other cameras.
        session.log(
          'Cannot read the password of camera ${camera.id}. '
          'Was cameraPasswordKey changed? Enter the password again.',
          level: LogLevel.error,
        );
      }
    }
    final actual = await _mediaMtx.paths();
    for (final path in actual.difference(wanted.keys.toSet())) {
      await _mediaMtx.removePath(path);
    }
    for (final MapEntry(key: path, value: source) in wanted.entries) {
      if (!actual.contains(path)) {
        await _mediaMtx.addPath(path, source);
      } else if (_sent[path] != source) {
        await _mediaMtx.updatePath(path, source);
      }
      _sent[path] = source;
    }
    // Last, since MediaMTX must know the paths first.
    _silentVideo.sync(silent);
  }
}
