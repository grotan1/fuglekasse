import 'dart:async';
import 'dart:io';

/// Starts ffmpeg to read video from [rtspUrl].
///
/// Everyone on the machine can see how a program was started. The address can
/// contain the password of a camera, so ffmpeg reads it from a list on its
/// standard input instead.
Future<Process> startFfmpeg(
  String rtspUrl, {
  required List<String> output,
  String logLevel = 'error',
  List<String> settings = const [],

  /// Leaves the sound at the camera.
  bool onlyVideo = false,

  /// Gives up when the camera does not answer for this long.
  Duration timeout = const Duration(seconds: 10),
}) async {
  final process = await Process.start('ffmpeg', [
    '-nostdin', '-hide_banner', '-loglevel', logLevel,
    ...settings,
    '-f', 'concat', '-safe', '0',
    // Nothing else can be opened from the list, such as files. The last one is
    // for cameras with an rtsps:// address.
    '-protocol_whitelist', 'pipe,rtsp,rtp,tcp,tls',
    '-i', 'pipe:0',
    ...output,
  ]);
  process.stdin.write(
    'ffconcat version 1.0\n'
    "file '${rtspUrl.replaceAll("'", '%27')}'\n"
    'option rtsp_transport tcp\n'
    'option timeout ${timeout.inMicroseconds}\n'
    '${onlyVideo ? 'option allowed_media_types video\n' : ''}',
  );
  // Fails if ffmpeg has already ended, which its exit code tells about too.
  unawaited(process.stdin.close().catchError((_) {}));
  return process;
}
