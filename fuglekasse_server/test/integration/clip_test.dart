import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fuglekasse_server/src/birdhouses/birdhouse_access.dart';
import 'package:fuglekasse_server/src/birdhouses/status_hub.dart';
import 'package:fuglekasse_server/src/clips/save_clip.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/pictures/picture_job.dart';
import 'package:fuglekasse_server/src/pictures/picture_store.dart';
import 'package:fuglekasse_server/src/settings/settings_store.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given video clips from a box', (sessionBuilder, endpoints) {
    late Session session;
    late Directory root;
    late PictureStore store;
    late Birdhouse box;
    late Camera camera;

    setUp(() async {
      session = sessionBuilder.build();
      root = await Directory.systemTemp.createTemp('fuglekasse_test');
      addTearDown(() => root.delete(recursive: true));
      store = PictureStore(await Directory('${root.path}/before').create());
      box = await addBox(session, 'garden', public: true);
      camera = await addCamera(session, box, 'lid');
    });

    List<String> files() => [
      for (final entry in root.listSync(recursive: true))
        if (entry is File) entry.path.split('/').last,
    ];

    Future<Clip> addClip(DateTime startedAt) async {
      final clip = await Clip.db.insertRow(
        session,
        Clip(
          cameraId: camera.id!,
          startedAt: startedAt,
          seconds: 20,
          fileKey: const Uuid().v4obj(),
        ),
      );
      await store.saveClip(
        clip,
        makeVideo: (target) => target.writeAsBytes([1, 2, 3]),
        picture: Uint8List.fromList([4]),
        thumbnail: Uint8List.fromList([5]),
      );
      return clip;
    }

    Future<List<Picture>> list({int limit = 20, DateTime? before}) => endpoints
        .clip
        .list(sessionBuilder, 'garden', limit: limit, before: before);

    test('they come newest first, a few at a time', () async {
      final clips = [
        for (final hour in [1, 2, 3])
          await addClip(DateTime.utc(2027, 5, 1, hour)),
      ];
      final newest = await list(limit: 2);
      expect(newest.map((c) => c.key), [clips[2].fileKey, clips[1].fileKey]);
      expect(newest.first.videoUrl, endsWith('/clips/${newest.first.key}.mp4'));
      expect(newest.first.videoSeconds, 20);
      final rest = await list(before: newest.last.takenAt);
      expect(rest.map((c) => c.key), [clips[0].fileKey]);
    });

    test('nobody can see those of a hidden box', () async {
      final clip = await addClip(DateTime.utc(2027, 5));
      Future<Clip?> find() =>
          BirdhouseAccess.findVisibleClip(session, clip.fileKey);
      expect(await find(), isNotNull);
      await Birdhouse.db.updateRow(
        session,
        box.copyWith(visibility: BirdhouseVisibility.private),
      );
      expect(await list(), isEmpty);
      expect(await find(), isNull);
    });

    test('old ones are removed after the time chosen for the box', () async {
      final job = PictureJob(store, StatusHub(), streamUrl: (path) => path);
      final now = DateTime.utc(2027, 5, 20);
      await addClip(DateTime.utc(2027, 5, 9));
      final kept = await addClip(DateTime.utc(2027, 5, 11));
      await job.removeOldClips(session, now: now);
      expect(await list(), hasLength(2), reason: '14 days is the default');

      await Birdhouse.db.updateRow(session, box.copyWith(keepClipsDays: 10));
      await job.removeOldClips(session, now: now);
      expect((await list()).map((c) => c.key), [kept.fileKey]);
      expect(files(), hasLength(3));
    });

    test('they move with the pictures to a new folder', () async {
      final clip = await addClip(DateTime.utc(2027, 5));
      final after = await Directory('${root.path}/after').create();
      await saveSettings(
        session,
        AppSettings(pictureFolder: after.path),
        store,
      );
      expect(await (await store.findClip(clip))!.readAsBytes(), [1, 2, 3]);
      await movePictures(session, store);
      final moved = (await store.findClip(clip))!;
      expect(moved.path, startsWith(after.path));
      expect(await moved.readAsBytes(), [1, 2, 3]);
      expect(await store.readClipPicture(clip, PictureSize.small), [5]);
      expect(await store.usedBytes(), 5);

      await store.deleteCamera(camera.id!);
      expect(files(), isEmpty);
    });

    test(
      'what was left by a stop is removed, but not what is in use',
      () async {
        final key = const Uuid().v4obj();
        final recording = await store.newRecording(camera.id!, key);
        await recording.writeAsBytes([1]);
        final own = await File('${recording.parent.path}/own.clip').create();
        await addClip(DateTime.utc(2027, 5));

        await store.removeUnfinished();
        expect(await recording.exists(), isTrue);
        await store.removeUnfinished(
          now: DateTime.now().add(const Duration(hours: 2)),
        );
        expect(await recording.exists(), isFalse);
        expect(await own.exists(), isTrue);
        expect(await store.usedBytes(), 5);
      },
    );

    /// Records 6 seconds as the server does.
    Future<File> record(UuidValue key) async {
      final file = await store.newRecording(camera.id!, key);
      final result = await Process.run('ffmpeg', [
        '-loglevel', 'error', '-f', 'lavfi', '-i', 'testsrc2=size=320x240',
        '-t', '6', '-c:v', 'libx264', '-preset', 'ultrafast', '-g', '25',
        // As after the camera has been on for a while.
        '-output_ts_offset', '5000',
        '-movflags', '+frag_keyframe+empty_moov+default_base_moof',
        '-f', 'mp4', '-y', file.path,
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      return file;
    }

    Future<void> save(UuidValue key, File file, {int? cameraId}) async {
      final picture = await Process.run('ffmpeg', [
        '-loglevel', 'error', '-f', 'lavfi', '-i', 'testsrc2=size=1280x720',
        '-frames:v', '1', '-f', 'mjpeg', 'pipe:1', //
      ], stdoutEncoding: null);
      await saveClip(
        session,
        store,
        cameraId: cameraId ?? camera.id!,
        recording: (
          key: key,
          file: file,
          picture: Uint8List.fromList(picture.stdout as List<int>),
          startedAt: DateTime.utc(2027, 5),
        ),
      );
    }

    test('a recording becomes a file that browsers can play', () async {
      final key = const Uuid().v4obj();
      await save(key, await record(key));
      final clip = (await Clip.db.find(session)).single;
      expect((clip.fileKey, clip.seconds), (key, 6));
      expect(
        files(),
        unorderedEquals(['$key.mp4', '$key-medium.jpg', '$key-small.jpg']),
      );
      final video = (await store.findClip(clip))!;
      final bytes = latin1.decode(await video.readAsBytes());
      expect(bytes, isNot(contains('moof')));
      expect(
        bytes.indexOf('moov'),
        lessThan(bytes.indexOf('mdat')),
        reason: 'it can start before all of it has come',
      );
      final info = await Process.run('ffmpeg', ['-i', video.path]);
      expect(info.stderr, contains('Duration: 00:00:06.00, start: 0.000000'));
    });

    test('nothing is left of a clip from a camera that is removed', () async {
      final key = const Uuid().v4obj();
      final file = await record(key);
      await expectLater(save(key, file, cameraId: 999999), throwsA(anything));
      expect(files(), isEmpty);
    });

    test('nothing is left of a recording that cannot be used', () async {
      final key = const Uuid().v4obj();
      final file = await store.newRecording(camera.id!, key);
      await file.writeAsBytes([1, 2, 3]);
      await expectLater(save(key, file), throwsStateError);
      expect(files(), isEmpty);
      expect(await Clip.db.count(session), 0);
    });
  });
}
