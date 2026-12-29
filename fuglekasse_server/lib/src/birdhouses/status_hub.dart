import 'dart:async';

import '../generated/protocol.dart';

/// Keeps everyone who has the page of a box open up to date.
///
/// Lives in memory, so it only works with a single Serverpod instance.
class StatusHub {
  final _watchers = <int, Set<StreamController<BoxStatus>>>{};
  final _cameras = <int, Camera?>{};

  /// The cameras that see movement.
  final _moving = <int>{};

  /// The status of a box now and each time it changes. Ends when [close] is
  /// called. [camera] is the camera in use.
  Stream<BoxStatus> watch(int birdhouseId, Camera? camera) {
    late final StreamController<BoxStatus> watcher;
    watcher = StreamController(
      onListen: () {
        _cameras.putIfAbsent(birdhouseId, () => camera);
        _watchers.putIfAbsent(birdhouseId, () => {}).add(watcher);
        _send(birdhouseId);
      },
      onCancel: () {
        if (_watchers[birdhouseId]?.remove(watcher) ?? false) {
          _send(birdhouseId);
        }
      },
    );
    return watcher.stream;
  }

  /// Tells the watchers if the camera in use was changed or went on or off.
  void update(int birdhouseId, Camera? camera) {
    final before = _cameras[birdhouseId];
    _cameras[birdhouseId] = camera;
    if (before?.id != camera?.id || before?.online != camera?.online) {
      _send(birdhouseId);
    }
  }

  /// Tells the watchers when something starts or stops moving.
  void setMoving(int cameraId, bool moving) {
    if (moving ? !_moving.add(cameraId) : !_moving.remove(cameraId)) return;
    for (final MapEntry(key: birdhouseId, value: camera) in _cameras.entries) {
      if (camera?.id == cameraId) _send(birdhouseId);
    }
  }

  /// Ends the streams of a box that visitors may no longer see.
  void close(int birdhouseId) {
    _cameras.remove(birdhouseId);
    for (final watcher in _watchers.remove(birdhouseId) ?? const {}) {
      unawaited(watcher.close());
    }
  }

  void _send(int birdhouseId) {
    final watchers = _watchers[birdhouseId] ?? const {};
    final camera = _cameras[birdhouseId];
    final status = BoxStatus(
      hasCamera: camera != null,
      online: camera?.online ?? false,
      lastSeenAt: camera?.lastSeenAt,
      moving: _moving.contains(camera?.id),
      viewers: watchers.length,
    );
    for (final watcher in watchers) {
      watcher.add(status);
    }
  }
}
