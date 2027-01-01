import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../cameras/frame_grabber.dart';
import '../generated/protocol.dart';
import '../pictures/picture_store.dart';
import 'clip_recorder.dart';

/// Makes a clip that visitors can see from [recording], and deletes its file.
Future<void> saveClip(
  Session session,
  PictureStore store, {
  required int cameraId,
  required Recording recording,
}) async {
  try {
    final clip = Clip(
      cameraId: cameraId,
      startedAt: recording.startedAt.toUtc(),
      seconds: 0,
      fileKey: recording.key,
    );
    final picture = await shrinkJpeg(recording.picture, width: 960);
    await store.saveClip(
      clip,
      makeVideo: (target) async {
        await _makePlayable(recording.file, target);
        clip.seconds = await _secondsIn(target);
      },
      picture: picture,
      thumbnail: await shrinkJpeg(picture, width: 320),
    );
    try {
      await Clip.db.insertRow(session, clip);
    } catch (_) {
      // For example because the camera was just removed.
      await store.deleteClip(clip);
      rethrow;
    }
  } finally {
    await PictureStore.deleteFile(recording.file);
  }
}

/// Makes an ordinary MP4 file. Browsers can then see how long it is, and start
/// before all of it has come.
Future<void> _makePlayable(File recording, File target) async {
  final start = await recording.openRead(0, 4096).expand((b) => b).toList();
  // Safari only plays H.265 with the other of its two names.
  final isH265 = latin1.decode(start).contains('hev1');
  final result = await Process.run('ffmpeg', [
    '-nostdin',
    '-hide_banner',
    '-loglevel',
    'error',
    '-y',
    '-f',
    'mp4',
    '-i',
    'file:${recording.path}',
    '-c',
    'copy',
    if (isH265) ...['-tag:v', 'hvc1'],
    '-movflags',
    '+faststart',
    '-f',
    'mp4',
    'file:${target.path}',
  ]);
  if (result.exitCode != 0) {
    throw StateError('ffmpeg could not make a clip: ${result.stderr}');
  }
}

/// How long a file from [_makePlayable] is.
Future<int> _secondsIn(File video) async {
  final start = BytesBuilder();
  await video.openRead(0, 4096).forEach(start.add);
  final bytes = start.takeBytes();
  // The box with the name mvhd has the number of units in a second 16 bytes
  // after its name begins, and then how many of them the video has.
  final name = latin1.decode(bytes).indexOf('mvhd');
  if (name < 0) throw const FormatException('Not a video in MP4');
  final data = ByteData.sublistView(bytes, name);
  return (data.getUint32(20) / data.getUint32(16)).round();
}
