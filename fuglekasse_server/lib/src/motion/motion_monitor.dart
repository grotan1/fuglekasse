import 'dart:async';
import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../birdhouses/status_hub.dart';
import '../generated/protocol.dart';
import '../pictures/picture_store.dart';
import '../pictures/save_picture.dart';
import '../settings/settings_store.dart';
import 'motion_tracker.dart';
import 'motion_video.dart';

/// How much of the picture changes, in percent.
typedef MotionLevel = ({double now, double peakLastMinute});

/// Looks for movement in the video of every camera that has it turned on.
class MotionMonitor {
  MotionMonitor(
    this._pod,
    this._store,
    this._statusHub, {
    required this.streamUrl,
  });

  final Serverpod _pod;
  final PictureStore _store;
  final StatusHub _statusHub;

  /// Where the server itself reads a path in MediaMTX.
  final String Function(String streamPath) streamUrl;

  final _watches = <int, _CameraWatch>{};

  /// Null when the camera is not being watched for movement.
  MotionLevel? levelOf(int cameraId) => _watches[cameraId]?.level;

  /// Starts and stops detectors to match the database. Also starts those again
  /// that have lost their video, so this must run regularly.
  Future<void> sync(Session session) async {
    final cameras = await Camera.db.find(
      session,
      where: (t) =>
          t.enabled.equals(true) &
          t.online.equals(true) &
          t.motionEnabled.equals(true),
    );
    final pictureInterval = Duration(
      seconds: (await loadSettings(session)).motionPictureSeconds,
    );
    final wanted = {for (final camera in cameras) camera.id!};
    for (final id in _watches.keys.toList()) {
      if (!wanted.contains(id)) _watches[id]!.stop();
    }
    for (final camera in cameras) {
      final watch = _watches[camera.id!];
      if (watch != null) {
        watch.configure(camera.motionLimit, pictureInterval);
      } else {
        await _start(camera, pictureInterval);
      }
    }
  }

  Future<void> _start(Camera camera, Duration pictureInterval) async {
    final watch = _CameraWatch(this, camera, pictureInterval);
    await watch.start();
    _watches[camera.id!] = watch;
    unawaited(watch.done.then((_) => _watches.remove(camera.id!)));
  }

  /// Ends events that were going on when the server stopped.
  static Future<void> closeOldEvents(Session session) async {
    final open = await MotionEvent.db.find(
      session,
      where: (t) => t.endedAt.equals(null),
    );
    for (final event in open) {
      event.endedAt = event.startedAt;
      await MotionEvent.db.updateRow(session, event);
    }
  }
}

/// The detector for one camera.
class _CameraWatch {
  _CameraWatch(this._monitor, Camera camera, Duration pictureInterval)
    : _cameraId = camera.id!,
      _streamPath = camera.streamPath,
      _tracker = MotionTracker(
        limit: camera.motionLimit,
        pictureInterval: pictureInterval,
        start: DateTime.now().add(const Duration(seconds: 5)),
      );

  final MotionMonitor _monitor;
  final int _cameraId;
  final String _streamPath;
  final MotionTracker _tracker;
  final _lastMinute = Queue<({DateTime at, double changed})>();

  late final MotionVideo _video;
  MotionEvent? _event;

  /// Database work, one thing at a time and in the right order.
  Future<void> _work = Future.value();

  void configure(double limit, Duration pictureInterval) => _tracker
    ..limit = limit
    ..pictureInterval = pictureInterval;

  MotionLevel? get level => _lastMinute.isEmpty
      ? null
      : (
          now: _lastMinute.last.changed,
          peakLastMinute: _lastMinute.map((m) => m.changed).reduce(max),
        );

  /// Completes when the video has ended and the last event is saved.
  late final Future<void> done;

  Future<void> start() async {
    _video = await MotionVideo.open(
      _monitor.streamUrl(_streamPath),
      _onMeasured,
    );
    done = _video.done.then((_) {
      if (_tracker.isMoving) _onEnded();
      return _work;
    });
  }

  void stop() => _video.close();

  void _onMeasured(double changed) {
    final now = DateTime.now();
    _lastMinute.add((at: now, changed: changed));
    while (now.difference(_lastMinute.first.at) > const Duration(minutes: 1)) {
      _lastMinute.removeFirst();
    }

    switch (_tracker.add(now, changed)) {
      case MotionChange.started:
        _onStarted(now);
      case MotionChange.ended:
        _onEnded();
      case null:
    }
    final picture = _video.latestPicture;
    if (picture != null && _tracker.takePicture(now)) {
      _onPicture(now, picture);
    }
  }

  void _onStarted(DateTime now) {
    _monitor._statusHub.setMoving(_cameraId, true);
    final peak = _tracker.peak;
    _do((session) async {
      _event = await MotionEvent.db.insertRow(
        session,
        MotionEvent(
          cameraId: _cameraId,
          startedAt: now.toUtc(),
          peakChange: peak,
        ),
      );
    });
  }

  void _onPicture(DateTime now, Uint8List picture) => _do((session) async {
    await savePicture(
      session,
      _monitor._store,
      cameraId: _cameraId,
      jpeg: picture,
      takenAt: now,
      motionEventId: _event?.id,
    );
  });

  void _onEnded() {
    _monitor._statusHub.setMoving(_cameraId, false);
    final (endedAt, peak) = (_tracker.lastMovement!.toUtc(), _tracker.peak);
    _do((session) async {
      final event = _event;
      _event = null;
      if (event == null) return;
      await MotionEvent.db.updateRow(
        session,
        event.copyWith(endedAt: endedAt, peakChange: peak),
      );
    });
  }

  void _do(Future<void> Function(Session session) work) {
    _work = _work.then((_) async {
      final session = await _monitor._pod.createSession(enableLogging: false);
      try {
        await work(session);
      } catch (error, stackTrace) {
        // For example because the camera was just removed.
        session.log(
          'Could not save movement from camera $_cameraId',
          level: LogLevel.warning,
          exception: error,
          stackTrace: stackTrace,
        );
      } finally {
        await session.close();
      }
    });
  }
}
