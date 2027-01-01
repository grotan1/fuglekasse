import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../required_password.dart';
import 'camera_passwords.dart';

/// The key for camera passwords comes from the password `cameraPasswordKey`.
CameraPasswords cameraPasswords(Session session) =>
    CameraPasswords(session.serverpod.requiredPassword('cameraPasswordKey'));

/// The address MediaMTX uses to read [camera], with username and password.
/// Must not be logged or sent to clients.
String sourceWithLogin(Camera camera, CameraPasswords passwords) =>
    _withLogin(camera.sourceUrl, camera, passwords);

/// The same for the small video, or null if [camera] has none.
String? smallSourceWithLogin(Camera camera, CameraPasswords passwords) =>
    switch (camera.smallSourceUrl) {
      null => null,
      final url => _withLogin(url, camera, passwords),
    };

String _withLogin(String url, Camera camera, CameraPasswords passwords) =>
    addLogin(
      url,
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
    throw InvalidInputException(problem: InputProblem.sourceUrlInvalid);
  }
  if (uri.userInfo.isNotEmpty) {
    throw InvalidInputException(problem: InputProblem.loginInSourceUrl);
  }
  return url;
}

/// The machine in [input], which can be only an IP address or name, or an
/// address with rtsp. The port is null unless it is for ONVIF.
({String host, int? port}) cameraHost(String input) {
  final text = input.trim();
  final uri = Uri.tryParse(text.contains('://') ? text : 'http://$text');
  if (uri == null ||
      !{'rtsp', 'rtsps', 'http'}.contains(uri.scheme) ||
      !RegExp(r'^[A-Za-z0-9.:_-]+$').hasMatch(uri.host) ||
      uri.userInfo.isNotEmpty) {
    throw InvalidInputException(problem: InputProblem.cameraHostInvalid);
  }
  return (
    host: uri.host,
    port: uri.scheme == 'http' && uri.hasPort ? uri.port : null,
  );
}
