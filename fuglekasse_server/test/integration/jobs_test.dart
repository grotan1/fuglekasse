import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fuglekasse_server/src/birdhouses/birdhouse_access.dart';
import 'package:fuglekasse_server/src/birdhouses/status_hub.dart';
import 'package:fuglekasse_server/src/cameras/camera_monitor.dart';
import 'package:fuglekasse_server/src/cameras/camera_passwords.dart';
import 'package:fuglekasse_server/src/cameras/media_mtx.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/pictures/picture_job.dart';
import 'package:fuglekasse_server/src/pictures/picture_store.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the camera check', (sessionBuilder, _) {
    late FakeMediaMtx fake;
    late CameraMonitor monitor;
    late Birdhouse box;

    setUp(() async {
      fake = await FakeMediaMtx.start();
      monitor = CameraMonitor(
        MediaMtx(fake.url, password: 'secret'),
        CameraPasswords('ab' * 32),
        StatusHub(),
      );
      box = await addBox(sessionBuilder.build(), 'garden', public: true);
    });
    tearDown(() => fake.stop());

    test('MediaMTX gets the same cameras as the database', () async {
      final session = sessionBuilder.build();
      await addCamera(session, box, 'new');
      await addCamera(session, box, 'moved');
      await addCamera(session, box, 'paused', enabled: false);
      fake.sources.addAll({
        'moved': 'rtsp://192.0.2.1/before',
        'paused': 'rtsp://192.0.2.1/paused',
        'unknown': 'rtsp://192.0.2.1/unknown',
      });

      await monitor.check(session);
      expect(fake.sources, {
        'new': 'rtsp://192.0.2.1/new',
        'moved': 'rtsp://192.0.2.1/moved',
      });
      final changes = fake.changes;
      await monitor.check(session);
      expect(fake.changes, changes, reason: 'nothing left to change');

      final moved = (await Camera.db.findFirstRow(
        session,
        where: (t) => t.streamPath.equals('moved'),
      ))!;
      await Camera.db.updateRow(
        session,
        moved.copyWith(sourceUsername: 'bird'),
      );
      await monitor.check(session);
      expect(fake.sources['moved'], 'rtsp://bird@192.0.2.1/moved');

      // As when MediaMTX restarts and forgets everything.
      fake.sources.clear();
      await monitor.check(session);
      expect(fake.sources.keys, unorderedEquals(['new', 'moved']));
    });

    test('a camera with an unreadable password does not stop others', () async {
      final session = sessionBuilder.build();
      final broken = await addCamera(session, box, 'broken');
      await Camera.db.updateRow(
        session,
        broken.copyWith(
          sourceUsername: 'bird',
          sourcePassword: CameraPasswords('cd' * 32).encrypt('secret'),
        ),
      );
      await addCamera(session, box, 'fine');
      await monitor.check(session);
      expect(fake.sources.keys, ['fine']);
    });

    test('cameras go on and off with their video', () async {
      final session = sessionBuilder.build();
      final id = (await addCamera(session, box, 'lid')).id!;
      Future<Camera> camera() async => (await Camera.db.findById(session, id))!;

      fake.online.add('lid');
      await monitor.check(session);
      expect((await camera()).online, isTrue);
      final seen = (await camera()).lastSeenAt;
      expect(seen, isNotNull);

      fake.online.clear();
      await monitor.check(session);
      expect((await camera()).online, isFalse);
      expect((await camera()).lastSeenAt, seen);

      // As when it loses power, and the connection is not closed.
      fake.online.add('lid');
      final start = DateTime.utc(2027, 5);
      DateTime after(int seconds) => start.add(Duration(seconds: seconds));
      await monitor.check(session, now: start);
      fake.frozen = true;
      await monitor.check(session, now: after(1));
      expect((await camera()).online, isTrue, reason: 'only a moment');
      await monitor.check(session, now: after(10));
      expect((await camera()).online, isFalse);
      expect((await camera()).lastSeenAt, start);
      fake.frozen = false;
      await monitor.check(session, now: after(20));
      expect((await camera()).online, isTrue);

      fake.online.add('lid');
      await monitor.check(session);
      expect(monitor.videoServerOnline, isTrue);
      await fake.stop();
      await monitor.check(session);
      expect((await camera()).online, isFalse);
      expect(monitor.videoServerOnline, isFalse);
    });

    test('only public cameras in use may be watched', () async {
      final session = sessionBuilder.build();
      final secret = await addBox(session, 'secret');
      await addCamera(session, box, 'lid');
      await addCamera(session, box, 'paused', enabled: false);
      await addCamera(session, secret, 'hidden');
      expect(await BirdhouseAccess.mayWatch(session, 'lid'), isTrue);
      for (final path in ['paused', 'hidden', 'missing', '']) {
        expect(await BirdhouseAccess.mayWatch(session, path), isFalse);
      }
    });
  });

  withServerpod('Given old pictures', (sessionBuilder, _) {
    test('one per hour is kept, and the files go too', () async {
      final session = sessionBuilder.build();
      final folder = await Directory.systemTemp.createTemp('fuglekasse_test');
      addTearDown(() => folder.delete(recursive: true));
      final store = PictureStore(folder);
      final box = await addBox(session, 'garden');
      final cameras = [
        await addCamera(session, box, 'one'),
        await addCamera(session, box, 'two'),
      ];

      final now = DateTime.utc(2027, 5, 20, 12);
      final old = DateTime.utc(2027, 5, 1, 10);
      final times = [
        old,
        old.add(const Duration(minutes: 5)),
        old.add(const Duration(minutes: 59)),
        old.add(const Duration(minutes: 60)),
        now.subtract(const Duration(minutes: 10)),
        now.subtract(const Duration(minutes: 5)),
      ];
      for (final camera in cameras) {
        for (final time in times) {
          await store.save(
            await addSnapshot(session, camera, time),
            picture: Uint8List(1),
            thumbnail: Uint8List(1),
          );
        }
      }

      final job = PictureJob(
        store,
        interval: const Duration(minutes: 5),
        streamUrl: (path) => path,
      );
      await job.removeOldPictures(session, now: now);

      for (final camera in cameras) {
        final left = await Snapshot.db.find(
          session,
          where: (t) => t.cameraId.equals(camera.id!),
          orderBy: (t) => t.takenAt,
        );
        expect(left.map((s) => s.takenAt), [
          times[0],
          times[3],
          times[4],
          times[5],
        ]);
        for (final snapshot in left) {
          expect(await store.file(snapshot).exists(), isTrue);
        }
      }
      final files = folder.listSync(recursive: true).whereType<File>();
      expect(files, hasLength(2 * 4 * 2));
    });
  });

  test('a changed or foreign camera password cannot be read', () {
    final passwords = CameraPasswords('ab' * 32);
    final stored = passwords.encrypt('blåmeis');
    expect(passwords.decrypt(stored), 'blåmeis');
    expect(passwords.encrypt('blåmeis'), isNot(stored));

    final bytes = base64.decode(stored);
    bytes.last ^= 1;
    expect(() => passwords.decrypt(base64.encode(bytes)), throwsA(anything));
    expect(
      () => CameraPasswords('cd' * 32).decrypt(stored),
      throwsA(anything),
    );
    expect(() => CameraPasswords('too short'), throwsArgumentError);
  });
}

/// Answers like the parts of MediaMTX's control API that are used.
class FakeMediaMtx {
  FakeMediaMtx._(this._server) {
    _server.listen(_answer);
  }

  static Future<FakeMediaMtx> start() async =>
      FakeMediaMtx._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;
  final sources = <String, String>{};
  final online = <String>{};
  var changes = 0;

  /// Whether the cameras have stopped sending.
  var frozen = false;
  var _bytes = 0;

  String get url => 'http://127.0.0.1:${_server.port}';

  Future<void> stop() => _server.close(force: true);

  Future<void> _answer(HttpRequest request) async {
    final body = await utf8.decodeStream(request);
    final path = request.uri.path;
    final name = request.uri.pathSegments.last;
    List<Object>? items;
    if (path == '/v3/config/paths/list') {
      items = [
        for (final MapEntry(:key, :value) in sources.entries)
          {'name': key, 'source': 'rtsp://<redacted>:<redacted>@$value'},
      ];
    } else if (path == '/v3/paths/list') {
      if (!frozen) _bytes += 1000;
      items = [
        for (final path in sources.keys)
          {
            'name': path,
            'online': online.contains(path),
            'inboundBytes': _bytes,
          },
      ];
    } else {
      changes++;
      if (path.startsWith('/v3/config/paths/delete/')) {
        sources.remove(name);
      } else {
        sources[name] = (jsonDecode(body) as Map)['source'] as String;
      }
    }
    request.response.write(
      jsonEncode({'pageCount': 1, 'items': ?items}),
    );
    await request.response.close();
  }
}
