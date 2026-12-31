import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/digests/sha1.dart';
import 'package:xml/xml.dart';

import '../generated/protocol.dart';

/// Why a camera could not tell which streams it has.
class OnvifException implements Exception {
  const OnvifException(this.problem);

  final CameraProblem problem;

  @override
  String toString() => 'OnvifException: ${problem.name}';
}

const _device = 'http://www.onvif.org/ver10/device/wsdl';
const _media = 'http://www.onvif.org/ver10/media/wsdl';

/// The newer service for video. The old one does not know H.265.
const _media2 = 'http://www.onvif.org/ver20/media/wsdl';
const _schema = 'http://www.onvif.org/ver10/schema';

/// Where cameras usually answer.
const _ports = [80, 8000, 8080, 8899, 2020];

/// Asks the camera at [host] over ONVIF which video streams it has.
///
/// Only reads from the camera. The addresses it answers with are only used on
/// [host], so that it cannot send us, or the login, to another machine.
Future<List<CameraStream>> findStreams(
  String host, {
  int? port,
  String? username,
  String? password,
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
  try {
    final camera = await _Camera.find(client, host, [
      ?port,
      if (port == null) ..._ports,
    ]);
    camera
      ..username = username
      ..password = password;
    return await camera.streams();
  } on XmlException {
    throw const OnvifException(CameraProblem.noVideo);
  } on TimeoutException {
    throw const OnvifException(CameraProblem.unreachable);
  } on IOException {
    throw const OnvifException(CameraProblem.unreachable);
  } finally {
    client.close(force: true);
  }
}

class _Camera {
  _Camera(this._client, this._address, this._clockOffset);

  static const _timeout = Duration(seconds: 6);
  static const _largestAnswer = 1024 * 1024;

  final HttpClient _client;
  final Uri _address;

  /// How far ahead of ours the clock of the camera is. It refuses logins with
  /// another time than its own.
  final Duration _clockOffset;
  String? username;
  String? password;

  /// The camera on the first of [ports] that answers.
  static Future<_Camera> find(
    HttpClient client,
    String host,
    List<int> ports,
  ) {
    final found = Completer<_Camera>();
    var left = ports.length;
    for (final port in ports) {
      final address = Uri(
        scheme: 'http',
        host: host,
        port: port,
        path: '/onvif/device_service',
      );
      () async {
        try {
          final camera = _Camera(client, address, Duration.zero);
          // The only question that needs no login.
          final answer = await camera._ask(
            address,
            '<GetSystemDateAndTime xmlns="$_device"/>',
          );
          if (answer.all('GetSystemDateAndTimeResponse').isEmpty) {
            throw const OnvifException(CameraProblem.unreachable);
          }
          if (found.isCompleted) return;
          found.complete(_Camera(client, address, _offset(answer)));
        } catch (_) {
          if (--left == 0 && !found.isCompleted) {
            found.completeError(
              const OnvifException(CameraProblem.unreachable),
            );
          }
        }
      }();
    }
    return found.future;
  }

  static Duration _offset(XmlNode answer) {
    final utc = answer.all('UTCDateTime').firstOrNull;
    int? part(String name) => int.tryParse(utc?.textOf(name) ?? '');
    if ((part('Year'), part('Month'), part('Day')) case (
      final year?,
      final month?,
      final day?,
    )) {
      return DateTime.utc(
        year,
        month,
        day,
        part('Hour') ?? 0,
        part('Minute') ?? 0,
        part('Second') ?? 0,
      ).difference(DateTime.now().toUtc());
    }
    return Duration.zero;
  }

  Future<List<CameraStream>> streams() async {
    final services = await _services();
    var streams = <CameraStream>[];
    if (services[_media2] case final address?) {
      try {
        streams = await _streams(address, isNew: true);
      } on OnvifException catch (error) {
        if (error.problem == CameraProblem.unauthorized) rethrow;
        // Some cameras say that they have it, but do not answer. Use the old.
      }
    }
    if (streams.isEmpty) {
      streams = await _streams(services[_media] ?? _address, isNew: false);
    }
    if (streams.isEmpty) throw const OnvifException(CameraProblem.noVideo);
    return streams
      ..sort((a, b) => (b.width * b.height).compareTo(a.width * a.height));
  }

  /// The address of each service in the camera, by namespace.
  Future<Map<String, Uri>> _services() async {
    final XmlNode answer;
    try {
      answer = await _ask(
        _address,
        '<GetServices xmlns="$_device">'
        '<IncludeCapability>false</IncludeCapability></GetServices>',
      );
    } on OnvifException catch (error) {
      if (error.problem == CameraProblem.unauthorized) rethrow;
      return _oldServices();
    }
    return {
      for (final service in answer.all('Service'))
        if ((service.textOf('Namespace'), service.textOf('XAddr')) case (
          final namespace?,
          final address?,
        ))
          namespace: ?_onThisCamera(address),
    };
  }

  /// For cameras from before GetServices.
  Future<Map<String, Uri>> _oldServices() async {
    final answer = await _ask(
      _address,
      '<GetCapabilities xmlns="$_device">'
      '<Category>Media</Category></GetCapabilities>',
    );
    final address = answer.all('Media').firstOrNull?.textOf('XAddr');
    return {_media: ?(address == null ? null : _onThisCamera(address))};
  }

  Future<List<CameraStream>> _streams(
    Uri service, {
    required bool isNew,
  }) async {
    final profiles = await _ask(
      service,
      isNew
          ? '<GetProfiles xmlns="$_media2"><Type>VideoEncoder</Type></GetProfiles>'
          : '<GetProfiles xmlns="$_media"/>',
    );
    final streams = <CameraStream>[];
    for (final profile in profiles.all('Profiles')) {
      final token = profile.getAttribute('token');
      final video = profile
          .all(isNew ? 'VideoEncoder' : 'VideoEncoderConfiguration')
          .firstOrNull;
      final codec = video?.textOf('Encoding');
      final width = int.tryParse(video?.textOf('Width') ?? '');
      final height = int.tryParse(video?.textOf('Height') ?? '');
      if (token == null || codec == null || width == null || height == null) {
        continue;
      }
      final url = await _streamUrl(service, token, isNew: isNew);
      // Several profiles can lead to the same stream.
      if (url == null || streams.any((stream) => stream.url == url)) continue;
      streams.add(
        CameraStream(
          url: url,
          codec: codec.toLowerCase().replaceAll('.', ''),
          width: width,
          height: height,
          frameRate: double.tryParse(
            video?.textOf('FrameRateLimit') ?? '',
          )?.round(),
        ),
      );
    }
    return streams;
  }

  Future<String?> _streamUrl(
    Uri service,
    String profile, {
    required bool isNew,
  }) async {
    final token = '<ProfileToken>${_escape(profile)}</ProfileToken>';
    final answer = await _ask(
      service,
      isNew
          ? '<GetStreamUri xmlns="$_media2">'
                '<Protocol>RTSP</Protocol>$token</GetStreamUri>'
          : '<GetStreamUri xmlns="$_media"><StreamSetup>'
                '<Stream xmlns="$_schema">RTP-Unicast</Stream>'
                '<Transport xmlns="$_schema"><Protocol>RTSP</Protocol></Transport>'
                '</StreamSetup>$token</GetStreamUri>',
    );
    final uri = Uri.tryParse(answer.textOf('Uri') ?? '');
    if (uri == null || !{'rtsp', 'rtsps'}.contains(uri.scheme)) return null;
    return uri.replace(host: _address.host, userInfo: '').toString();
  }

  /// Cameras often answer with an address from another network.
  Uri? _onThisCamera(String address) {
    final uri = Uri.tryParse(address);
    if (uri == null || !{'http', 'https'}.contains(uri.scheme)) return null;
    return _address.replace(
      path: uri.path,
      query: uri.hasQuery ? uri.query : null,
    );
  }

  Future<XmlNode> _ask(Uri address, String question) =>
      _send(address, question).timeout(_timeout);

  Future<XmlNode> _send(Uri address, String question) async {
    final request = await _client.postUrl(address);
    request
      ..followRedirects = false
      ..headers.set(
        HttpHeaders.contentTypeHeader,
        'application/soap+xml; charset=utf-8',
      );
    final body = utf8.encode(
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<s:Envelope xmlns:s="http://www.w3.org/2003/05/soap-envelope">'
      '<s:Header>${_login()}</s:Header><s:Body>$question</s:Body></s:Envelope>',
    );
    // Some cameras do not understand an answer in chunks.
    request.contentLength = body.length;
    request.add(body);
    final response = await request.close();

    final bytes = BytesBuilder(copy: false);
    await for (final part in response) {
      bytes.add(part);
      if (bytes.length > _largestAnswer) {
        throw const OnvifException(CameraProblem.noVideo);
      }
    }
    final text = utf8.decode(bytes.takeBytes(), allowMalformed: true);
    if (response.statusCode == HttpStatus.ok) {
      final answer = XmlDocument.parse(text);
      if (answer.all('Fault').isEmpty) return answer;
    }
    final refused =
        response.statusCode == HttpStatus.unauthorized ||
        response.statusCode == HttpStatus.forbidden ||
        text.contains(
          RegExp('NotAuthorized|FailedAuthentication|InvalidSecurity'),
        );
    throw OnvifException(
      refused ? CameraProblem.unauthorized : CameraProblem.noVideo,
    );
  }

  /// The password itself is not sent, only a digest of it that works once.
  String _login() {
    final username = this.username;
    if (username == null) return '';
    final random = Random.secure();
    final nonce = Uint8List.fromList([
      for (var i = 0; i < 16; i++) random.nextInt(256),
    ]);
    final now = DateTime.now().toUtc().add(_clockOffset);
    final created = '${now.toIso8601String().split('.').first}Z';
    final digest = SHA1Digest().process(
      Uint8List.fromList([
        ...nonce,
        ...utf8.encode(created),
        ...utf8.encode(password ?? ''),
      ]),
    );
    const security = 'http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss';
    return '<Security s:mustUnderstand="1" '
        'xmlns="$security-wssecurity-secext-1.0.xsd"><UsernameToken>'
        '<Username>${_escape(username)}</Username>'
        '<Password Type="$security-username-token-profile-1.0#PasswordDigest">'
        '${base64.encode(digest)}</Password>'
        '<Nonce EncodingType="$security-soap-message-security-1.0#Base64Binary">'
        '${base64.encode(nonce)}</Nonce>'
        '<Created xmlns="$security-wssecurity-utility-1.0.xsd">$created</Created>'
        '</UsernameToken></Security>';
  }

  static String _escape(String text) =>
      const HtmlEscape(HtmlEscapeMode.element).convert(text);
}

/// Cameras use different prefixes, so only the last part of names is compared.
extension on XmlNode {
  Iterable<XmlElement> all(String name) =>
      descendantElements.where((element) => element.name.local == name);

  String? textOf(String name) => all(name).firstOrNull?.innerText.trim();
}
