import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fuglekasse_server/src/cameras/camera_source.dart';
import 'package:fuglekasse_server/src/cameras/onvif.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:pointycastle/digests/sha1.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

/// Plays the part of a camera.
class FakeCamera {
  FakeCamera(this._server) : port = _server.port {
    _server.listen((request) async {
      final body = await utf8.decodeStream(request);
      paths.add(request.uri.path);
      final (status, answer) = _answer(request.uri.path, body);
      request.response
        ..statusCode = status
        ..write(
          '<e:Envelope xmlns:e="http://www.w3.org/2003/05/soap-envelope" '
          'xmlns:x="urn:x"><e:Body>$answer</e:Body></e:Envelope>',
        );
      await request.response.close();
    });
  }

  static Future<FakeCamera> start() async =>
      FakeCamera(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;
  final paths = <String>[];
  var isNew = true;

  /// Three hours behind, and very strict about it.
  final clock = DateTime.now().toUtc().subtract(const Duration(hours: 3));

  final int port;
  Future<void> stop() => _server.close(force: true);

  bool _mayRead(String body) {
    final header = XmlDocument.parse(body).descendantElements;
    String? text(String name) =>
        header.where((e) => e.name.local == name).firstOrNull?.innerText;
    final created = text('Created');
    if (text('Username') != 'b&rd' || created == null) return false;
    final digest = SHA1Digest().process(
      Uint8List.fromList([
        ...base64.decode(text('Nonce')!),
        ...utf8.encode('${created}p<ss'),
      ]),
    );
    return text('Password') == base64.encode(digest) &&
        DateTime.parse(created).difference(clock).abs() <
            const Duration(seconds: 20);
  }

  (int, String) _answer(String path, String body) {
    if (body.contains('GetSystemDateAndTime')) {
      return (
        200,
        '<x:GetSystemDateAndTimeResponse><x:UTCDateTime>'
            '<x:Time><x:Hour>${clock.hour}</x:Hour><x:Minute>${clock.minute}</x:Minute>'
            '<x:Second>${clock.second}</x:Second></x:Time>'
            '<x:Date><x:Year>${clock.year}</x:Year><x:Month>${clock.month}</x:Month>'
            '<x:Day>${clock.day}</x:Day></x:Date>'
            '</x:UTCDateTime></x:GetSystemDateAndTimeResponse>',
      );
    }
    if (!_mayRead(body)) {
      return (400, '<e:Fault><x:Value>ter:NotAuthorized</x:Value></e:Fault>');
    }
    if (body.contains('GetServices')) {
      if (!isNew) return (500, '<e:Fault>ActionNotSupported</e:Fault>');
      return (
        200,
        // An address on another machine must not be followed.
        '<x:Service><x:Namespace>http://www.onvif.org/ver20/media/wsdl</x:Namespace>'
            '<x:XAddr>http://192.0.2.77/onvif/media2</x:XAddr></x:Service>',
      );
    }
    if (body.contains('GetCapabilities')) {
      return (
        200,
        '<x:Media><x:XAddr>http://192.0.2.77:81/onvif/media</x:XAddr></x:Media>',
      );
    }
    if (body.contains('GetProfiles')) {
      String profile(String token, String codec, int width, int height) {
        final settings =
            '<x:Encoding>$codec</x:Encoding><x:Resolution><x:Width>$width</x:Width>'
            '<x:Height>$height</x:Height></x:Resolution><x:RateControl>'
            '<x:FrameRateLimit>15</x:FrameRateLimit></x:RateControl>';
        return '<x:Profiles token="$token">${isNew ? '<x:Configurations><x:VideoEncoder>$settings</x:VideoEncoder></x:Configurations>' : '<x:VideoEncoderConfiguration>$settings</x:VideoEncoderConfiguration>'}</x:Profiles>';
      }

      return (
        200,
        '${profile('sub', 'H264', 640, 480)}'
            '${profile('main', isNew ? 'H265' : 'H264', 2560, 1920)}'
            '${profile('copy', 'H264', 640, 480)}'
            '<x:Profiles token="empty"/>',
      );
    }
    final stream = body.contains('>main<') ? 'main' : 'sub';
    return (
      200,
      '<x:Uri>rtsp://a:b@192.0.2.77:554/$stream?x=1&amp;y=2</x:Uri>',
    );
  }
}

void main() {
  late FakeCamera camera;
  setUp(() async {
    camera = await FakeCamera.start();
    addTearDown(camera.stop);
  });

  Future<List<CameraStream>> find({String password = 'p<ss'}) => findStreams(
    '127.0.0.1',
    port: camera.port,
    username: 'b&rd',
    password: password,
  );
  Matcher fails(CameraProblem problem) => throwsA(
    isA<OnvifException>().having((e) => e.problem, 'problem', problem),
  );

  test('streams are found, the largest first and only on the camera', () async {
    final streams = await find();
    expect(streams.map((s) => s.url), [
      'rtsp://127.0.0.1:554/main?x=1&y=2',
      'rtsp://127.0.0.1:554/sub?x=1&y=2',
    ]);
    expect(streams.map((s) => s.codec), ['h265', 'h264']);
    expect(
      (streams.first.width, streams.first.height, streams.first.frameRate),
      (2560, 1920, 15),
    );
    expect(camera.paths, contains('/onvif/media2'));
  });

  test('older cameras work too', () async {
    camera.isNew = false;
    expect((await find()).map((s) => s.codec), ['h264', 'h264']);
    expect(camera.paths, contains('/onvif/media'));
  });

  test('a wrong password and a machine without ONVIF are told apart', () async {
    await expectLater(find(password: 'no'), fails(CameraProblem.unauthorized));
    await camera.stop();
    await expectLater(find(), fails(CameraProblem.unreachable));
  });

  test('the camera can be written as an IP address or with rtsp', () {
    expect(cameraHost(' 192.0.2.1 '), (host: '192.0.2.1', port: null));
    expect(cameraHost('192.0.2.1:8000'), (host: '192.0.2.1', port: 8000));
    expect(
      cameraHost('rtsp://192.0.2.1:554/stream'),
      (host: '192.0.2.1', port: null),
    );
    for (final wrong in ['', 'to ord', 'file:///etc/passwd', 'a:b@192.0.2.1']) {
      expect(
        () => cameraHost(wrong),
        throwsA(isA<InvalidInputException>()),
        reason: wrong,
      );
    }
  });
}
