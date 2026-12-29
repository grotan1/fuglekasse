import 'dart:io';

/// Where browsers reach MediaMTX. Set `VIDEO_BASE_URL` outside development.
final _videoBaseUrl =
    Platform.environment['VIDEO_BASE_URL'] ?? 'http://localhost:8888';

/// The address of the HLS playlist for a path in MediaMTX.
String hlsUrlFor(String streamPath) => '$_videoBaseUrl/$streamPath/index.m3u8';
