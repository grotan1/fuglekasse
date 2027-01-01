import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../cameras/ffmpeg.dart';
import 'jpeg_splitter.dart';

/// Reads a video twice a second with ffmpeg, and tells how much of the picture
/// changed each time. Can also keep the newest picture.
class MotionVideo {
  MotionVideo._(this._process, void Function(double changed) onMeasured) {
    _process.stdout
        .transform(const JpegSplitter())
        .listen((picture) => _latestPicture = picture);
    _process.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((line) {
          // Other lines are not logged, because they can show the address.
          final average = _measurement.firstMatch(line)?[1];
          if (average != null) onMeasured(double.parse(average) / 255 * 100);
        });
  }

  static Future<MotionVideo> open(
    String rtspUrl,
    void Function(double changed) onMeasured, {
    required bool keepPicture,
  }) async => MotionVideo._(
    await startFfmpeg(
      rtspUrl,
      onlyVideo: true,
      // One thread everywhere. More of them hold on to pictures, which costs
      // memory and makes the pictures late.
      settings: ['-threads', '1', '-filter_threads', '1'],
      output: [
        '-filter_complex',
        keepPicture ? '$_split;[small]$_measure' : '[0:v]fps=2,$_measure',
        if (keepPicture) ...[
          '-map',
          '[picture]',
          '-threads',
          '1',
          '-q:v',
          '4',
          '-f',
          'mjpeg',
          'pipe:1',
        ],
        '-map',
        '[change]',
        '-f',
        'null',
        '-',
      ],
    ),
    onMeasured,
  );

  static const _split =
      "[0:v]fps=2,split[large][small];"
      "[large]scale='min(1920,iw)':-2[picture]";

  /// The small picture is blurred to hide noise, and compared with the one
  /// before. Pixels that differ by more than 20 of 255 become white, so the
  /// average brightness is the share of the picture that changed.
  static const _measure =
      "scale=320:-2,gblur=sigma=1.5,format=gray,"
      "tblend=all_mode=difference,lut=y='if(gt(val,20),255,0)',signalstats,"
      "metadata=print:key=lavfi.signalstats.YAVG:file='pipe\\:2':direct=1"
      "[change]";

  static final _measurement = RegExp(r'signalstats\.YAVG=([\d.]+)');

  final Process _process;

  /// The newest picture from the video, at most half a second old. Null if they
  /// are not kept.
  Uint8List? get latestPicture => _latestPicture;
  Uint8List? _latestPicture;

  /// Completes when the video is lost or [close] is called.
  Future<void> get done => _process.exitCode;

  void close() => _process.kill();
}
