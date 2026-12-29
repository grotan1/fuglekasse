import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../required_password.dart';
import 'camera_passwords.dart';

/// The key for camera passwords comes from the password `cameraPasswordKey`.
CameraPasswords cameraPasswords(Session session) =>
    CameraPasswords(session.serverpod.requiredPassword('cameraPasswordKey'));

/// The address MediaMTX uses to read [camera], with username and password.
/// Must not be logged or sent to clients.
String sourceWithLogin(Camera camera, CameraPasswords passwords) => addLogin(
  camera.sourceUrl,
  camera.sourceUsername,
  camera.sourcePassword == null
      ? null
      : passwords.decrypt(camera.sourcePassword!),
);

/// Adds a login to an RTSP address.
String addLogin(String url, String? username, String? password) {
  if (username == null) return url;
  final login = [
    username,
    ?password,
  ].map(Uri.encodeComponent).join(':');
  return url.replaceFirst('://', '://$login@');
}

/// Returns [input] tidied up, or throws [InvalidInputException].
///
/// Only RTSP is accepted, so that the form cannot be used to make the server
/// fetch other things on the home network.
String validSourceUrl(String input) {
  final url = input.trim();
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !{'rtsp', 'rtsps'}.contains(uri.scheme) ||
      uri.host.isEmpty ||
      url.contains(RegExp(r'\s'))) {
    throw InvalidInputException(
      message: 'The address must look like rtsp://192.168.1.20:554/stream1',
    );
  }
  if (uri.userInfo.isNotEmpty) {
    throw InvalidInputException(
      message:
          'Put the username and password in their own fields, '
          'not in the address.',
    );
  }
  return url;
}
