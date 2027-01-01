import 'dart:async';
import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../birdhouses/status_hub.dart';
import '../cameras/camera_passwords.dart';
import '../cameras/camera_source.dart';
import '../clips/clip_recorder.dart';
import '../clips/save_clip.dart';
import '../generated/protocol.dart';
import '../pictures/picture_store.dart';
import '../pictures/save_picture.dart';
import '../settings/settings_store.dart';
import 'key_frames.dart';
import 'motion_tracker.dart';
import 'motion_video.dart';
import 'video_choice.dart';

/// How much of the picture changes, in percent.
typedef MotionLevel = ({double now, double peakLastMinute});

/// Looks for movement in the video of every camera that has it turned on, and
/// saves pictures and video clips of it if the box should have them.
class MotionMonitor {
  MotionMonitor(
    this._pod,
    this._store,
    this._statusHub,
    this._passwords, {
    required this.streamUrl,
  });

  final Serverpod _pod;
  final PictureStore _store;
  final StatusHub _statusHub;
  final CameraPasswords _passwords;

  /// Where the server itself reads a path in MediaMTX.
  final String Function(String streamPath) streamUrl;

  final _watches = <int, _CameraWatch>{};
  final _choice = VideoChoice();

  /// Null when the camera is not being watched for movement.
  MotionLevel? levelOf(int cameraId) => _watches[cameraId]?.level;

  /// Which video is used for it. Null when the camera is not being watched.
  DetectorVideo? videoOf(int cameraId) => _watches[cameraId]?.use;

  /// Starts and stops detectors to match the database. Also starts those again
  /// that have lost their video, so this must run regularly.
  Future<void> sync(Session session) async {
    final cameras = await Camera.db.find(
      session,
      where: (t) =>
          t.enabled.equals(true) &
          t.online.equals(true) &
          t.motionEnabled.equals(true),
      include: Camera.include(birdhouse: Birdhouse.include()),
    );
    final settings = await loadSettings(session);
    final wanted = {for (final camera in cameras) camera.id!};
    for (final id in _watches.keys.toList()) {
      if (!wanted.contains(id)) _watches[id]!.stop();
    }
    _choice.keepOnly(wanted);
    for (final camera in cameras) {
      final small = _smallVideoOf(camera);
      final use = _choice.use(camera.id!, small, DateTime.now());
      final watch = _watches[camera.id!];
      if (watch != null) {
        final isChanged = watch.smallVideo != small;
        // Trying the small video again can wait until nothing moves.
        if (!isChanged && (watch.use == use || watch.isMoving)) {
          watch.configure(camera, settings);
          continue;
        }
        watch.stop();
        await watch.done;
      }
      await _start(camera, settings, small, use);
    }
  }

  Future<void> _start(
    Camera camera,
    AppSettings settings,
    String? small,
    DetectorVideo use,
  ) async {
    final id = camera.id!;
    final watch = _CameraWatch(this, camera, smallVideo: small, use: use);
    await watch.start();
    watch.configure(camera, settings);
    _watches[id] = watch;
    unawaited(
      watch.done.then((_) {
        _watches.remove(id);
        if (watch.useInstead case final instead?) {
          _choice.failed(id, small!, instead, DateTime.now());
        }
      }),
    );
  }

  /// The small video with the login of the camera. It is read straight from the
  /// camera, so there is no path in MediaMTX that someone else could watch.
  String? _smallVideoOf(Camera camera) {
    try {
      return smallSourceWithLogin(camera, _passwords);
    } catch (_) {
      // The password cannot be read. The camera check tells about it.
      return null;
    }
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
  /// [camera] must include its box.
  _CameraWatch(
    this._monitor,
    Camera camera, {
    required this.smallVideo,
    required this.use,
  }) : _cameraId = camera.id!,
       _streamPath = camera.streamPath,
       _tracker = MotionTracker(
         limit: camera.motionLimit,
         pictureInterval: Duration(
           seconds: camera.birdhouse!.motionPictureSeconds,
         ),
         start: DateTime.now().add(const Duration(seconds: 5)),
       );

  /// A small video that works has been measured long before this.
  static const _startTime = Duration(seconds: 30);

  /// How long movement has lasted when it is noticed: two pictures a second are
  /// compared with the one before.
  static const _noticedAfter = Duration(milliseconds: 500);

  final MotionMonitor _monitor;

  /// The small video of the camera, also when [use] says that it is not used.
  final String? smallVideo;
  final DetectorVideo use;
  final int _cameraId;
  final String _streamPath;
  final MotionTracker _tracker;
  final _lastMinute = Queue<({DateTime at, double changed})>();

  late final MotionVideo _video;

  /// Pictures from the large video, when the detector looks at the small one.
  late final KeyFrames? _keyFrames = _usesSmall
      ? KeyFrames(_monitor.streamUrl(_streamPath))
      : null;
  var _stopped = false;

  /// What must be used from now on, when the small video turned out not to work.
  DetectorVideo? get useInstead => _useInstead;
  DetectorVideo? _useInstead;

  MotionEvent? _event;
  var _takesPictures = false;

  /// Database work, one thing at a time and in the right order.
  Future<void> _work = Future.value();

  late final _clips = ClipRecorder(
    _monitor._store,
    cameraId: _cameraId,
    streamUrl: _monitor.streamUrl(_streamPath),
    onRecorded: (recording) => _do(
      (session) => saveClip(
        session,
        _monitor._store,
        cameraId: _cameraId,
        recording: recording,
      ),
    ),
    onFailed: (error, stackTrace) =>
        _do((_) => Error.throwWithStackTrace(error, stackTrace)),
  );

  bool get _usesSmall => use == DetectorVideo.small;

  bool get isMoving => _tracker.isMoving;

  /// Uses what the admin has chosen now. [camera] must include its box.
  void configure(Camera camera, AppSettings settings) {
    final box = camera.birdhouse!;
    _tracker
      ..limit = camera.motionLimit
      ..pictureInterval = Duration(seconds: box.motionPictureSeconds);
    _takesPictures = box.motionPictures;
    // Clips have a picture too.
    _keyFrames?.configure(wanted: box.motionPictures || box.recordClips);
    _clips.configure(
      box.recordClips
          ? (
              longest: Duration(seconds: box.clipSeconds),
              pause: Duration(minutes: box.clipPauseMinutes),
            )
          : null,
      // The same as when the admin gets an alert.
      leaveFree: settings.diskAlertGigabytes * 1000 * 1000 * 1000,
    );
  }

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
      _usesSmall ? smallVideo! : _monitor.streamUrl(_streamPath),
      _onMeasured,
      keepPicture: !_usesSmall,
    );
    final sinceStart = Stopwatch()..start();
    final tooLate = Timer(_startTime, () {
      if (_usesSmall && _lastMinute.isEmpty) _giveUpSmall();
    });
    done = _video.done.then((_) async {
      tooLate.cancel();
      // When it ends later than that, the connection was lost.
      if (_usesSmall && !_stopped && sinceStart.elapsed < _startTime) {
        _useInstead = DetectorVideo.largeSmallFailed;
      }
      _keyFrames?.configure(wanted: false);
      if (_tracker.isMoving) _onEnded();
      await _clips.stop();
      await _work;
    });
  }

  void stop() {
    _stopped = true;
    _video.close();
  }

  void _giveUpSmall([DetectorVideo use = DetectorVideo.largeSmallFailed]) {
    _useInstead = use;
    stop();
  }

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
    final movesNow = _tracker.isMoving && _tracker.lastMovement == now;
    if (_keyFrames case final keyFrames?) {
      if (keyFrames.areTooFew) {
        return _giveUpSmall(DetectorVideo.largeFewKeyFrames);
      }
      if (movesNow) _onMovementInSmall(keyFrames, now);
      return;
    }
    final picture = _video.latestPicture;
    if (picture == null || !movesNow) return;
    _clips.onMovement(now, picture);
    if (_takesPictures && _tracker.takePicture(now)) _onPicture(now, picture);
  }

  /// The newest key frame can be from before the movement, and then it does not
  /// show what moved. So this waits for the next one.
  void _onMovementInSmall(KeyFrames keyFrames, DateTime now) {
    final since = now.subtract(_noticedAfter);
    final latest = keyFrames.latest;
    if (latest != null && _clips.onMovement(now, latest.jpeg)) {
      keyFrames.firstFrom(since, (p) => _clips.replacePicture(p.jpeg));
    }
    if (_takesPictures && _tracker.takePicture(now)) {
      keyFrames.firstFrom(since, (p) => _onPicture(p.at, p.jpeg));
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
