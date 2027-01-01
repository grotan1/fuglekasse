import 'dart:async';

import '../generated/protocol.dart';

/// Keeps everyone who has the page of a box open up to date.
///
/// Lives in memory, so it only works with a single Serverpod instance.
class StatusHub {
  final _watchers = <int, Set<StreamController<BoxStatus>>>{};
  final _cameras = <int, List<Camera>>{};

  /// The cameras that see movement.
  final _moving = <int>{};

  /// How many times pictures or clips were deleted from each box.
  final _pictureDeletions = <int, int>{};

  /// Goes up each time a box is closed.
  var _closings = 0;

  /// The value of [_closings] when each box was closed the last time.
  final _closedAt = <int, int>{};

  /// To be read before looking up whether someone may see a box, see [watch].
  int get now => _closings;

  /// The status of a box now and each time it changes. Ends when [close] is
  /// called, or at once if it was called after [checkedAt]. Otherwise a box that
  /// is hidden while someone opens it would still be shown to them. [cameras]
  /// are those in use.
  Stream<BoxStatus> watch(
    int birdhouseId,
    List<Camera> cameras, {
    required int checkedAt,
  }) {
    late final StreamController<BoxStatus> watcher;
    watcher = StreamController(
      onListen: () {
        if ((_closedAt[birdhouseId] ?? 0) > checkedAt) {
          unawaited(watcher.close());
          return;
        }
        _cameras.putIfAbsent(birdhouseId, () => cameras);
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

  /// Tells the watchers if a camera was added, removed or renamed, or went on
  /// or off.
  void update(int birdhouseId, List<Camera> cameras) {
    final before = _cameras[birdhouseId] ?? const [];
    _cameras[birdhouseId] = cameras;
    final same =
        before.length == cameras.length &&
        before.indexed.every((entry) {
          final (index, camera) = entry;
          final now = cameras[index];
          return camera.id == now.id &&
              camera.name == now.name &&
              camera.online == now.online;
        });
    if (!same) _send(birdhouseId);
  }

  /// Tells the watchers when something starts or stops moving.
  void setMoving(int cameraId, bool moving) {
    if (moving ? !_moving.add(cameraId) : !_moving.remove(cameraId)) return;
    for (final MapEntry(key: birdhouseId, value: cameras) in _cameras.entries) {
      if (cameras.any((camera) => camera.id == cameraId)) _send(birdhouseId);
    }
  }

  /// Tells the watchers that some pictures or clips are gone.
  void picturesDeleted(int birdhouseId) {
    _pictureDeletions.update(birdhouseId, (n) => n + 1, ifAbsent: () => 1);
    _send(birdhouseId);
  }

  /// Ends the streams of a box that visitors may no longer see.
  void close(int birdhouseId) {
    _closedAt[birdhouseId] = ++_closings;
    _cameras.remove(birdhouseId);
    for (final watcher in _watchers.remove(birdhouseId) ?? const {}) {
      unawaited(watcher.close());
    }
  }

  void _send(int birdhouseId) {
    final watchers = _watchers[birdhouseId] ?? const {};
    final cameras = _cameras[birdhouseId] ?? const [];
    final status = BoxStatus(
      cameras: [
        for (final camera in cameras)
          CameraStatus(
            id: camera.id!,
            name: camera.name,
            online: camera.online,
            lastSeenAt: camera.lastSeenAt,
            moving: _moving.contains(camera.id),
          ),
      ],
      viewers: watchers.length,
      pictureDeletions: _pictureDeletions[birdhouseId] ?? 0,
    );
    for (final watcher in watchers) {
      watcher.add(status);
    }
  }
}
