import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../generated/protocol.dart';

/// One picture from a video stream.
typedef Frame = ({
  Uint8List jpeg,
  String codec,
  int width,
  int height,
  bool hasAudio,
});

/// Thrown when no picture could be fetched.
class FrameException implements Exception {
  FrameException(this.problem);

  final CameraProblem problem;

  @override
  String toString() => 'FrameException: ${problem.name}';
}

/// Fetches one picture from an RTSP address with ffmpeg.
///
/// The address can contain a password, so neither it nor the output from
/// ffmpeg is ever put in an error message.
Future<Frame> grabFrame(
  String rtspUrl, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final process = await Process.start('ffmpeg', [
    '-nostdin', '-hide_banner', '-loglevel', 'info',
    '-rtsp_transport', 'tcp',
    // Gives up on an address that does not answer. In microseconds.
    '-timeout', '5000000',
    '-i', rtspUrl,
    // Larger pictures take a lot of space and look the same on a screen.
    '-vf', "scale='min(1920,iw)':-2",
    '-frames:v', '1', '-q:v', '4', '-f', 'mjpeg', 'pipe:1',
  ]);
  final killer = Timer(timeout, () => process.kill(ProcessSignal.sigkill));
  final (picture, log, _) = await (
    process.stdout.fold(
      BytesBuilder(copy: false),
      (all, part) => all..add(part),
    ),
    process.stderr.transform(const Utf8Decoder(allowMalformed: true)).join(),
    process.exitCode,
  ).wait;
  killer.cancel();

  final jpeg = picture.takeBytes();
  final video = RegExp(
    r'Stream #0.*Video: (\w+).*?, (\d{2,5})x(\d{2,5})',
  ).firstMatch(log);
  if (jpeg.isEmpty || video == null) throw FrameException(_problemIn(log));
  return (
    jpeg: jpeg,
    codec: video[1]!,
    width: int.parse(video[2]!),
    height: int.parse(video[3]!),
    hasAudio: log.contains(RegExp('Stream #0.*Audio: ')),
  );
}

CameraProblem _problemIn(String log) {
  if (log.contains('401 Unauthorized') || log.contains('403 Forbidden')) {
    return CameraProblem.unauthorized;
  }
  // Some cameras answer 400 when there is no such stream.
  if (log.contains('404 Not Found') || log.contains('400 Bad Request')) {
    return CameraProblem.notFound;
  }
  // Written once the camera has described its stream.
  if (log.contains('Input #0')) return CameraProblem.noVideo;
  return CameraProblem.unreachable;
}

/// Makes a small version of a JPEG picture.
Future<Uint8List> shrinkJpeg(Uint8List jpeg, {int width = 320}) async {
  final process = await Process.start('ffmpeg', [
    '-hide_banner',
    '-loglevel',
    'error',
    '-f',
    'mjpeg',
    '-i',
    'pipe:0',
    '-vf',
    'scale=$width:-2',
    '-q:v',
    '5',
    '-f',
    'mjpeg',
    'pipe:1',
  ]);
  unawaited(process.stderr.drain<void>());
  final output = process.stdout.fold(
    BytesBuilder(copy: false),
    (all, part) => all..add(part),
  );
  process.stdin.add(jpeg);
  await process.stdin.close();
  final small = (await output).takeBytes();
  if (await process.exitCode != 0 || small.isEmpty) {
    throw StateError('ffmpeg could not shrink a picture.');
  }
  return small;
}
