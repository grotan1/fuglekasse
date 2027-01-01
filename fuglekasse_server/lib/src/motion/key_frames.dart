import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../cameras/ffmpeg.dart';
import 'jpeg_splitter.dart';

/// A picture from a camera, and when it came.
typedef TimedPicture = ({DateTime at, Uint8List jpeg});

/// Keeps the newest key frame of a video as a picture.
///
/// A key frame is a whole picture, and most cameras send one every few seconds.
/// Those between only tell what changed. Leaving them out needs about an eighth
/// of the processor.
class KeyFrames {
  KeyFrames(this._rtspUrl);

  final String _rtspUrl;
  final _rhythm = KeyFrameRhythm();

  /// Those who wait for the next picture.
  final _waiting = <void Function(TimedPicture picture)>[];

  Process? _process;
  Future<void>? _running;
  var _wanted = false;

  TimedPicture? get latest => _latest;
  TimedPicture? _latest;

  /// Whether the key frames come too seldom to show what moved.
  bool get areTooFew => _rhythm.isTooSlow(DateTime.now());

  /// Also starts again after the video was lost, so this must be called
  /// regularly.
  void configure({required bool wanted}) {
    _wanted = wanted;
    if (wanted) {
      _running ??= _run().whenComplete(() => _running = null);
    } else {
      _process?.kill();
      _waiting.clear();
      _latest = null;
    }
  }

  /// Calls [use] with the first picture from [time] or later. That is at once if
  /// it is already here. Never calls it if the pictures are turned off first.
  void firstFrom(DateTime time, void Function(TimedPicture picture) use) {
    final latest = _latest;
    if (latest != null && !latest.at.isBefore(time)) {
      use(latest);
    } else if (_wanted) {
      _waiting.add(use);
    }
  }

  Future<void> _run() async {
    _rhythm.start(DateTime.now());
    try {
      final process = _process = await startFfmpeg(
        _rtspUrl,
        onlyVideo: true,
        settings: [
          '-threads', '1', '-filter_threads', '1', //
          '-skip_frame', 'nokey',
        ],
        output: [
          '-vf', "scale='min(1920,iw)':-2", '-fps_mode', 'passthrough', //
          '-threads', '1', '-q:v', '4',
          // Or the end of a picture could wait for the next one.
          '-flush_packets', '1', '-f', 'mjpeg', 'pipe:1',
        ],
      );
      // Turned off while it started.
      if (!_wanted) process.kill();
      // Not logged, because it can show the address with the password.
      unawaited(process.stderr.drain<void>());
      await process.stdout.transform(const JpegSplitter()).forEach(_onPicture);
      await process.exitCode;
    } on ProcessException {
      // Tries again the next time, like when the video is lost.
    } finally {
      _process = null;
      _rhythm.stop();
    }
  }

  void _onPicture(Uint8List jpeg) {
    if (!_wanted) return;
    final picture = (at: DateTime.now(), jpeg: jpeg);
    _rhythm.add(picture.at);
    _latest = picture;
    final waiting = _waiting.toList();
    _waiting.clear();
    for (final use in waiting) {
      use(picture);
    }
  }
}

/// Finds out whether key frames come often enough.
class KeyFrameRhythm {
  /// A bird can come and go in the time between two that are further apart.
  static const longestGap = Duration(seconds: 6);

  /// Without any picture for this long, there is no need to wait for more.
  static const patience = Duration(seconds: 30);

  DateTime? _last;
  var _isFirst = true;
  var _longGaps = 0;

  void start(DateTime time) {
    _last = time;
    _isFirst = true;
    _longGaps = 0;
  }

  void stop() => _last = null;

  void add(DateTime time) {
    // It takes a while to connect, so what came before the first says nothing.
    if (!_isFirst) {
      _longGaps = time.difference(_last!) > longestGap ? _longGaps + 1 : 0;
    }
    _isFirst = false;
    _last = time;
  }

  /// Two long gaps in a row, so that a short break in the network does not count.
  bool isTooSlow(DateTime time) => switch (_last) {
    null => false,
    final last => _longGaps >= 2 || time.difference(last) > patience,
  };
}
