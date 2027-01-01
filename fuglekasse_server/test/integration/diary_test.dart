import 'dart:io';

import 'package:fuglekasse_server/src/birdhouses/status_hub.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/pictures/picture_job.dart';
import 'package:fuglekasse_server/src/pictures/picture_store.dart';
import 'package:fuglekasse_server/src/services.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the diary of a box', (sessionBuilder, endpoints) {
    final admin = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        const Uuid().v4(),
        {Scope.admin},
      ),
    );
    final egg = DateTime.utc(2027, 4, 20, 7);
    final hatching = DateTime.utc(2027, 5, 4, 12);

    late Session session;
    late Birdhouse box;
    late Camera camera;
    late Snapshot snapshot;
    late Clip clip;

    Future<Clip> addClip(DateTime startedAt) => Clip.db.insertRow(
      session,
      Clip(
        cameraId: camera.id!,
        startedAt: startedAt,
        seconds: 20,
        fileKey: const Uuid().v4obj(),
      ),
    );

    setUp(() async {
      final folder = await Directory.systemTemp.createTemp('fuglekasse_test');
      addTearDown(() => folder.delete(recursive: true));
      pictureStore = PictureStore(folder);
      session = sessionBuilder.build();
      box = await addBox(session, 'garden', public: true);
      camera = await addCamera(session, box, 'lid');
      snapshot = await addSnapshot(session, camera, egg);
      clip = await addClip(hatching);
    });

    Future<List<DiaryNote>> diary([TestSessionBuilder? who]) =>
        endpoints.diary.list(who ?? sessionBuilder, 'garden');

    Future<void> add(UuidValue key, DiaryKind kind, [String? note]) =>
        endpoints.admin.addToDiary(admin, key, kind, note);

    Matcher refusedWith(InputProblem problem) => throwsA(
      isA<InvalidInputException>().having((e) => e.problem, 'problem', problem),
    );

    test('visitors see what happened, newest first', () async {
      await add(snapshot.fileKey, DiaryKind.firstEgg, '  Finally!  ');
      await add(clip.fileKey, DiaryKind.hatched, ' ');

      final [hatched, first] = await diary();
      expect(hatched.kind, DiaryKind.hatched);
      expect(hatched.happenedAt, hatching);
      expect(hatched.note, isNull);
      expect(hatched.picture!.key, clip.fileKey);
      expect(hatched.picture!.videoUrl, isNotNull);
      expect(first.kind, DiaryKind.firstEgg);
      expect(first.happenedAt, egg);
      expect(first.note, 'Finally!');
      expect(first.picture!.key, snapshot.fileKey);
      expect(first.picture!.videoUrl, isNull);
      expect(first.cameraId, camera.id);

      await addBox(session, 'forest', public: true);
      expect(await endpoints.diary.list(sessionBuilder, 'forest'), isEmpty);
    });

    test('only the admin sees the one of a private box', () async {
      await add(snapshot.fileKey, DiaryKind.firstEgg);
      await Birdhouse.db.updateRow(
        session,
        box.copyWith(visibility: BirdhouseVisibility.private),
      );
      expect(await diary(), isEmpty);
      expect(await diary(admin), hasLength(1));
    });

    test('a picture is there only once', () async {
      await add(snapshot.fileKey, DiaryKind.firstEgg, 'One');
      await add(snapshot.fileKey, DiaryKind.eggs, 'Two');
      final entry = (await diary()).single;
      expect(entry.kind, DiaryKind.eggs);
      expect(entry.note, 'Two');
    });

    test('it can be changed, and removed without the picture', () async {
      await add(snapshot.fileKey, DiaryKind.firstEgg, 'One');
      final id = (await diary()).single.id;
      await endpoints.admin.changeDiary(admin, id, DiaryKind.visit, null);
      final entry = (await diary()).single;
      expect(entry.kind, DiaryKind.visit);
      expect(entry.note, isNull);
      expect(entry.happenedAt, egg);

      await endpoints.admin.removeFromDiary(admin, id);
      await endpoints.admin.removeFromDiary(admin, id);
      expect(await diary(), isEmpty);
      expect(await Snapshot.db.count(session), 1);
      await expectLater(
        endpoints.admin.changeDiary(admin, id, DiaryKind.visit, null),
        refusedWith(InputProblem.diaryEntryGone),
      );
    });

    test('a missing picture and a long note are refused', () async {
      await expectLater(
        add(const Uuid().v4obj(), DiaryKind.visit),
        refusedWith(InputProblem.pictureGone),
      );
      await expectLater(
        add(snapshot.fileKey, DiaryKind.visit, 'a' * 501),
        refusedWith(InputProblem.diaryNoteTooLong),
      );
      await add(snapshot.fileKey, DiaryKind.visit, 'a' * 500);
      expect(await diary(), hasLength(1));
    });

    test('what happened stays when its picture is deleted', () async {
      await add(snapshot.fileKey, DiaryKind.firstEgg, 'One');
      await add(clip.fileKey, DiaryKind.hatched);
      await endpoints.admin.deletePicture(admin, snapshot.fileKey);
      await endpoints.admin.deleteClip(admin, clip.fileKey);
      final [hatched, first] = await diary();
      expect(hatched.picture, isNull);
      expect(hatched.cameraId, isNull);
      expect(first.picture, isNull);
      expect(first.note, 'One');
      expect(first.happenedAt, egg);

      await endpoints.admin.deleteBirdhouse(admin, box.id!);
      expect(await DiaryEntry.db.count(session), 0);
    });

    test('its pictures and clips are not deleted when they get old', () async {
      await Birdhouse.db.updateRow(session, box.copyWith(keepHourlyDays: 30));
      final sameHour = await addSnapshot(
        session,
        camera,
        egg.add(const Duration(minutes: 5)),
      );
      await addSnapshot(session, camera, egg.add(const Duration(minutes: 9)));
      await addClip(hatching.add(const Duration(minutes: 5)));
      await add(sameHour.fileKey, DiaryKind.firstEgg);
      await add(clip.fileKey, DiaryKind.hatched);
      final job = PictureJob(
        pictureStore,
        StatusHub(),
        streamUrl: (path) => path,
      );

      // Old enough for one per hour, and then too old for that too.
      final thinned = egg.add(Duration(days: box.keepAllDays + 1));
      await job.removeOldPictures(session, now: thinned);
      expect(
        (await Snapshot.db.find(session)).map((s) => s.id),
        unorderedEquals([snapshot.id, sameHour.id]),
      );
      final muchLater = egg.add(const Duration(days: 5000));
      await job.removeOldPictures(session, now: muchLater);
      await job.removeOldClips(session, now: muchLater);
      expect((await Snapshot.db.find(session)).single.id, sameHour.id);
      expect((await Clip.db.find(session)).single.id, clip.id);

      // Then it goes as any other.
      for (final entry in await diary()) {
        await endpoints.admin.removeFromDiary(admin, entry.id);
      }
      await job.removeOldPictures(session, now: muchLater);
      await job.removeOldClips(session, now: muchLater);
      expect(await Snapshot.db.count(session), 0);
      expect(await Clip.db.count(session), 0);
    });
  });
}
