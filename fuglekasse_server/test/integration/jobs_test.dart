import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fuglekasse_server/src/birdhouses/birdhouse_access.dart';
import 'package:fuglekasse_server/src/birdhouses/status_hub.dart';
import 'package:fuglekasse_server/src/cameras/camera_monitor.dart';
import 'package:fuglekasse_server/src/cameras/camera_passwords.dart';
import 'package:fuglekasse_server/src/cameras/media_mtx.dart';
import 'package:fuglekasse_server/src/cameras/silent_video.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/pictures/picture_job.dart';
import 'package:fuglekasse_server/src/pictures/picture_store.dart';
import 'package:fuglekasse_server/src/settings/settings_store.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the camera check', (sessionBuilder, _) {
    late FakeMediaMtx fake;
    late CameraMonitor monitor;
    late FakeSilentVideo silent;
    late StatusHub hub;
    late Birdhouse box;

    setUp(() async {
      fake = await FakeMediaMtx.start();
      monitor = CameraMonitor(
        MediaMtx(fake.url, password: 'secret'),
        CameraPasswords('ab' * 32),
        hub = StatusHub(),
        silent = FakeSilentVideo(),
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

    test('MediaMTX never gets the address of a camera without sound', () async {
      final session = sessionBuilder.build();
      final camera = await addCamera(session, box, 'lid', sound: false);
      const source = 'rtsp://192.0.2.1/lid';
      await monitor.check(session);
      expect(fake.sources, {'lid': 'publisher'});
      expect(silent.sources, {'lid': source});

      await Camera.db.updateRow(session, camera.copyWith(soundEnabled: true));
      await monitor.check(session);
      expect(fake.sources, {'lid': source});
      expect(silent.sources, isEmpty);

      await Camera.db.updateRow(session, camera.copyWith(enabled: false));
      await monitor.check(session);
      expect(fake.sources, isEmpty);
      expect(silent.sources, isEmpty);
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

    test('the page of a private box is told when its camera goes on', () async {
      final session = sessionBuilder.build();
      final secret = await addBox(session, 'secret');
      final camera = await addCamera(session, secret, 'hidden');
      final statuses = StreamIterator(
        hub.watch(secret.id!, [camera], checkedAt: hub.now),
      );
      await statuses.moveNext();
      expect(statuses.current.cameras.single.online, isFalse);
      fake.online.add('hidden');
      await monitor.check(session);
      await statuses.moveNext();
      expect(statuses.current.cameras.single.online, isTrue);
      await statuses.cancel();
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

  withServerpod('Given two boxes with a camera each', (sessionBuilder, _) {
    test('regular pictures follow the choice for each box', () async {
      final session = sessionBuilder.build();
      final garden = await addBox(session, 'garden');
      final forest = await addBox(session, 'forest');
      final lid = await addCamera(session, garden, 'lid', online: true);
      final tree = await addCamera(session, forest, 'tree', online: true);
      final job = PictureJob(
        PictureStore(Directory.systemTemp),
        StatusHub(),
        streamUrl: (path) => throw StateError(path),
      );
      // The job stops at the first camera that is due.
      Matcher takesFrom(String path) =>
          throwsA(isA<StateError>().having((e) => e.message, 'path', path));
      Future<void> every(Birdhouse box, int minutes) => Birdhouse.db.updateRow(
        session,
        box.copyWith(pictureIntervalMinutes: minutes),
      );

      await expectLater(job.takeDuePictures(session), takesFrom('lid'));
      await every(garden, 0);
      await expectLater(job.takeDuePictures(session), takesFrom('tree'));
      await every(forest, 0);
      await job.takeDuePictures(session);

      final earlier = DateTime.now().subtract(const Duration(minutes: 10));
      await addSnapshot(session, lid, earlier);
      await addSnapshot(session, tree, earlier);
      await every(garden, 30);
      await every(forest, 7);
      await expectLater(job.takeDuePictures(session), takesFrom('tree'));
      await every(forest, 30);
      await job.takeDuePictures(session);
    });
  });

  withServerpod('Given pictures in a folder', (sessionBuilder, _) {
    late Session session;
    late Directory root, before, after;
    late PictureStore store;
    late Snapshot snapshot;

    setUp(() async {
      session = sessionBuilder.build();
      root = await Directory.systemTemp.createTemp('fuglekasse_test');
      addTearDown(() => root.delete(recursive: true));
      before = await Directory('${root.path}/before').create();
      after = await Directory('${root.path}/after').create();
      store = PictureStore(before);
      final box = await addBox(session, 'garden');
      final camera = await addCamera(session, box, 'lid');
      snapshot = await addSnapshot(session, camera, DateTime.utc(2027));
      await store.save(
        snapshot,
        picture: Uint8List.fromList([1, 2, 3]),
        medium: Uint8List.fromList([5, 6]),
        thumbnail: Uint8List.fromList([4]),
      );
    });

    List<String> filesIn(Directory folder) => [
      for (final entry in folder.listSync(recursive: true))
        if (entry is File) entry.path.split('/').last,
    ];

    Future<void> change(String? folder) =>
        saveSettings(session, AppSettings(pictureFolder: folder), store);

    test('they move to a new folder, and can be seen all the time', () async {
      final own = File('${before.path}/${snapshot.cameraId}/holiday.jpg');
      await own.writeAsString('not ours');

      await change('${after.path}/');
      expect(store.isMoving, isTrue);
      expect(await store.read(snapshot), [1, 2, 3]);
      await expectLater(change(null), throwsA(isA<InvalidInputException>()));

      // As after a restart of the server.
      store = PictureStore(before);
      await store.use(await loadSettings(session));
      expect(store.isMoving, isTrue);
      await movePictures(session, store);

      expect(store.isMoving, isFalse);
      expect((await loadSettings(session)).movingPicturesFrom, isNull);
      expect(await store.read(snapshot), [1, 2, 3]);
      expect(await store.read(snapshot, size: PictureSize.small), [4]);
      expect(await store.read(snapshot, size: PictureSize.medium), [5, 6]);
      expect(await store.usedBytes(), 6);
      expect(filesIn(after), hasLength(3));
      expect(filesIn(before), ['holiday.jpg']);

      await store.deleteCamera(snapshot.cameraId);
      expect(filesIn(after), isEmpty);
    });

    test('nothing is lost when the new path leads to the same place', () async {
      final link = await Link('${root.path}/link').create(before.path);
      await change(link.path);
      expect(store.isMoving, isFalse);
      await movePictures(session, store);
      expect(await store.read(snapshot), [1, 2, 3]);
      expect(filesIn(before), hasLength(3));
    });

    test('a picture deleted while it waits to be moved stays gone', () async {
      await change(after.path);
      await store.delete(snapshot);
      await movePictures(session, store);
      expect(filesIn(before), isEmpty);
      expect(filesIn(after), isEmpty);
    });

    test('folders that cannot be used are refused', () async {
      final locked = await Directory('${root.path}/locked').create();
      await Process.run('chmod', ['555', locked.path]);
      for (final (folder, problem) in [
        ('bilder', InputProblem.folderPathNotFull),
        ('${root.path}/missing', InputProblem.folderNotFound),
        (locked.path, InputProblem.folderNotWritable),
      ]) {
        await expectLater(
          change(folder),
          throwsA(
            isA<InvalidInputException>().having(
              (e) => e.problem,
              'problem',
              problem,
            ),
          ),
          reason: folder,
        );
      }
      expect(store.isMoving, isFalse);
      expect(await store.read(snapshot), [1, 2, 3]);
    });

    test('nothing is saved elsewhere if the folder disappears', () async {
      await change(after.path);
      await movePictures(session, store);
      await after.delete(recursive: true);
      await expectLater(
        store.save(
          snapshot,
          picture: Uint8List(1),
          medium: Uint8List(1),
          thumbnail: Uint8List(1),
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await after.exists(), isFalse);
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
            medium: Uint8List(1),
            thumbnail: Uint8List(1),
          );
        }
      }

      final hub = StatusHub();
      Future<int> deletions() async =>
          (await hub
                  .watch(cameras.first.birdhouseId, [], checkedAt: hub.now)
                  .first)
              .pictureDeletions;
      final job = PictureJob(
        store,
        hub,
        streamUrl: (path) => path,
      );
      await job.removeOldPictures(session, now: now);
      expect(await deletions(), 1);
      // Nobody is disturbed when there is nothing to remove.
      await job.removeOldPictures(session, now: now);
      expect(await deletions(), 1);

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
          expect(await store.read(snapshot), isNotNull);
        }
      }
      final files = folder.listSync(recursive: true).whereType<File>();
      expect(files, hasLength(2 * 4 * 3));

      // Keeps one per hour for 4 more days, so that the ones from 1 May go.
      Future<List<DateTime>> left() async => [
        for (final snapshot in await Snapshot.db.find(
          session,
          where: (t) => t.cameraId.equals(cameras.first.id!),
          orderBy: (t) => t.takenAt,
        ))
          snapshot.takenAt,
      ];
      // Another box keeps its own.
      final other = await addBox(session, 'forest');
      await Birdhouse.db.updateRow(session, other.copyWith(keepHourlyDays: 0));
      final tree = await addCamera(session, other, 'tree');
      for (final time in times) {
        await addSnapshot(session, tree, time);
      }
      Future<void> keepHourly(int days) =>
          Birdhouse.db.updateRow(session, box.copyWith(keepHourlyDays: days));
      await keepHourly(6);
      await job.removeOldPictures(session, now: now);
      expect(await left(), hasLength(4));
      expect(
        await Snapshot.db.count(
          session,
          where: (t) => t.cameraId.equals(tree.id!),
        ),
        2,
      );
      await keepHourly(4);
      await job.removeOldPictures(session, now: now);
      expect(await left(), [times[4], times[5]]);
      expect(
        folder.listSync(recursive: true).whereType<File>(),
        hasLength(2 * 2 * 3),
      );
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

/// Remembers what it was asked for, instead of starting ffmpeg.
class FakeSilentVideo implements SilentVideo {
  var sources = <String, String>{};

  @override
  void sync(Map<String, String> sources) => this.sources = sources;

  @override
  String Function(String streamPath) get publishUrl =>
      throw UnimplementedError();
}
