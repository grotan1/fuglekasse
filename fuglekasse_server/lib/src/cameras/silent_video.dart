import 'dart:async';
import 'dart:io';

/// Passes on the video of some cameras to MediaMTX, without their sound.
///
/// MediaMTX cannot leave the sound out itself. The camera is only asked for its
/// video, so the sound never gets this far.
class SilentVideo {
  SilentVideo({required this.publishUrl});

  /// Where the server sends video for a path in MediaMTX.
  final String Function(String streamPath) publishUrl;

  final _relays = <String, _Relay>{};

  /// Starts and stops relays to match [sources], which has the address of the
  /// camera for each path.
  void sync(Map<String, String> sources) {
    for (final MapEntry(key: path, value: relay) in _relays.entries.toList()) {
      if (sources[path] != relay.source) {
        relay.stop();
        _relays.remove(path);
      }
    }
    for (final MapEntry(key: path, value: source) in sources.entries) {
      _relays[path] ??= _Relay(source, publishUrl(path))..start();
    }
  }
}

/// Keeps ffmpeg running for one camera.
class _Relay {
  _Relay(this.source, this._target);

  static const _retryDelay = Duration(seconds: 5);

  final String source;
  final String _target;

  Process? _process;
  Timer? _retry;
  var _stopped = false;

  Future<void> start() async {
    try {
      final process = await Process.start('ffmpeg', [
        '-nostdin', '-hide_banner', '-loglevel', 'error',
        '-rtsp_transport', 'tcp', '-allowed_media_types', 'video',
        // Gives up when the camera goes silent. In microseconds.
        '-timeout', '10000000',
        '-i', source,
        '-map', '0:v:0', '-c', 'copy',
        '-f', 'rtsp', '-rtsp_transport', 'tcp', _target,
        // A line for each picture. ffmpeg stops when nobody can receive them,
        // so it does not go on alone if the server is killed.
        '-map', '0:v:0', '-c', 'copy', '-f', 'framecrc', 'pipe:1',
      ]);
      _process = process;
      if (_stopped) process.kill();
      unawaited(process.stdout.drain<void>());
      // Not logged, because it can show the address with the password.
      unawaited(process.stderr.drain<void>());
      await process.exitCode;
    } on ProcessException {
      // Tries again below, like when the camera does not answer.
    }
    if (!_stopped) _retry = Timer(_retryDelay, start);
  }

  void stop() {
    _stopped = true;
    _retry?.cancel();
    _process?.kill();
  }
}
