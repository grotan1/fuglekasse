import 'dart:io';

import 'birdhouses/private_address.dart';
import 'cameras/stream_password.dart';

final _environment = Platform.environment;

/// Whether only programs on this machine may connect. Used where there is no
/// container network between the server and others, see lxc.sh.
final onlyThisMachine = _environment['ONLY_THIS_MACHINE'] == 'true';

/// Where browsers reach the API. Set `API_BASE_URL` outside development.
final apiBaseUrl = _environment['API_BASE_URL'] ?? 'http://localhost:8080/';

/// Where browsers reach MediaMTX. Set `VIDEO_BASE_URL` outside development.
final _videoBaseUrl = _environment['VIDEO_BASE_URL'] ?? 'http://localhost:8888';

/// Where the server itself reads video from MediaMTX.
final _rtspBaseUrl =
    _environment['MEDIAMTX_RTSP_URL'] ?? 'rtsp://127.0.0.1:8554';

/// Where MediaMTX's control API is. Only the server may reach it.
final mediaMtxApiUrl =
    _environment['MEDIAMTX_API_URL'] ?? 'http://127.0.0.1:9997';

/// Where still pictures are stored, unless the admin has chosen a folder.
final pictureDirectory = Directory(_environment['PICTURE_DIR'] ?? 'snapshots');

/// The user name the server itself uses in MediaMTX.
const mediaMtxUser = 'fuglekasse';

/// The address of the HLS playlist for a path in MediaMTX. MediaMTX adds
/// [access] to the addresses of the video itself.
String hlsUrlFor(String streamPath, {String? access}) => Uri.parse(
  '$_videoBaseUrl/$streamPath/index.m3u8',
).replace(queryParameters: accessQuery(access)).toString();

/// The address the server uses to read a path in MediaMTX, or to send to it.
/// It has a password that only works for this path.
String rtspUrlFor(String streamPath, String serverPassword) {
  final password = streamPassword(serverPassword, streamPath);
  return '${_rtspBaseUrl.replaceFirst('://', '://$mediaMtxUser:$password@')}'
      '/$streamPath';
}
