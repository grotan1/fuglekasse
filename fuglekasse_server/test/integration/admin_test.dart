import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:fuglekasse_server/src/cameras/camera_source.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/pictures/picture_store.dart';
import 'package:fuglekasse_server/src/services.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the admin endpoint', (sessionBuilder, endpoints) {
    TestSessionBuilder signedIn(Set<Scope> scopes) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        const Uuid().v4(),
        scopes,
      ),
    );
    final admin = signedIn({Scope.admin});

    late Birdhouse box;
    setUp(() async {
      final folder = await Directory.systemTemp.createTemp('fuglekasse_test');
      addTearDown(() => folder.delete(recursive: true));
      pictureStore = PictureStore(folder);
      box = await addBox(sessionBuilder.build(), 'garden', public: true);
    });

    CameraInput input({
      int? id,
      String url = 'rtsp://192.0.2.1/stream',
      String? small,
      String? username = 'bird',
      String? password,
    }) => CameraInput(
      id: id,
      birdhouseId: box.id!,
      name: 'Lid',
      enabled: true,
      sourceUrl: url,
      smallSourceUrl: small,
      username: username,
      password: password,
    );

    Matcher refusedWith(InputProblem problem) => throwsA(
      isA<InvalidInputException>().having((e) => e.problem, 'problem', problem),
    );

    test('every method refuses visitors and ordinary users', () async {
      final calls = <Future<Object?> Function(TestSessionBuilder)>[
        endpoints.admin.overview,
        (s) => endpoints.admin.saveBirdhouse(s, box),
        (s) => endpoints.admin.deleteBirdhouse(s, box.id!),
        (s) => endpoints.admin.saveCamera(s, input()),
        (s) => endpoints.admin.deleteCamera(s, 1),
        (s) => endpoints.admin.deletePicture(s, const Uuid().v4obj()),
        (s) => endpoints.admin.deleteClip(s, const Uuid().v4obj()),
        (s) => endpoints.admin.addToDiary(
          s,
          const Uuid().v4obj(),
          DiaryKind.visit,
          null,
        ),
        (s) => endpoints.admin.changeDiary(s, 1, DiaryKind.visit, null),
        (s) => endpoints.admin.removeFromDiary(s, 1),
        (s) => endpoints.admin.testCamera(s, input()),
        (s) => endpoints.admin.findStreams(s, input()),
        endpoints.admin.settings,
        (s) => endpoints.admin.changeSettings(s, AppSettings()),
        (s) => endpoints.admin.testAlert(s, AppSettings()),
        (s) => endpoints.admin.changePassword(s, current: 'a', changed: 'b'),
      ];
      for (final call in calls) {
        await expectLater(
          () => call(sessionBuilder),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
        await expectLater(
          () => call(signedIn({})),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
      }
    });

    test('a camera password is stored encrypted and never sent back', () async {
      final saved = await endpoints.admin.saveCamera(
        admin,
        input(password: 'p@ss/word'),
      );
      expect(saved.hasPassword, isTrue);

      final session = sessionBuilder.build();
      final camera = (await Camera.db.findById(session, saved.id))!;
      expect(camera.sourcePassword, isNot(contains('p@ss')));
      expect(
        sourceWithLogin(camera, cameraPasswords(session)),
        'rtsp://bird:p%40ss%2Fword@192.0.2.1/stream',
      );

      final overview = await endpoints.admin.overview(admin);
      expect('$overview', isNot(contains('p@ss')));
      expect('$overview', isNot(contains(camera.sourcePassword!)));
    });

    test('a saved password is kept, but not for another machine', () async {
      final saved = await endpoints.admin.saveCamera(
        admin,
        input(password: 'secret'),
      );
      final moved = await endpoints.admin.saveCamera(
        admin,
        input(id: saved.id, url: 'rtsp://192.0.2.1/other'),
      );
      expect(moved.hasPassword, isTrue);

      final elsewhere = input(id: saved.id, url: 'rtsp://192.0.2.99/stream');
      for (final call in [
        endpoints.admin.saveCamera,
        endpoints.admin.testCamera,
        endpoints.admin.findStreams,
      ]) {
        await expectLater(
          () => call(admin, elsewhere),
          refusedWith(InputProblem.cameraPasswordNeeded),
        );
      }
    });

    test('only RTSP addresses without a login are accepted', () async {
      for (final url in [
        'http://192.0.2.1/',
        'file:///etc/passwd',
        '-version',
        'rtsp://',
        '',
      ]) {
        await expectLater(
          () => endpoints.admin.testCamera(admin, input(url: url)),
          refusedWith(InputProblem.sourceUrlInvalid),
          reason: url,
        );
      }
      await expectLater(
        () => endpoints.admin.testCamera(
          admin,
          input(url: 'rtsp://bird:secret@192.0.2.1/'),
        ),
        refusedWith(InputProblem.loginInSourceUrl),
      );
    });

    test('the small video must come from the same camera', () async {
      final saved = await endpoints.admin.saveCamera(
        admin,
        input(small: ' rtsp://192.0.2.1/small ', password: 'secret'),
      );
      expect(saved.smallSourceUrl, 'rtsp://192.0.2.1/small');

      // Otherwise the saved password could be sent anywhere.
      for (final call in [
        endpoints.admin.saveCamera,
        endpoints.admin.testCamera,
      ]) {
        await expectLater(
          () => call(admin, input(id: saved.id, small: 'rtsp://192.0.2.99/a')),
          refusedWith(InputProblem.smallVideoElsewhere),
        );
        for (final (url, problem) in [
          ('http://192.0.2.1/', InputProblem.sourceUrlInvalid),
          ('rtsp://bird:secret@192.0.2.1/', InputProblem.loginInSourceUrl),
        ]) {
          await expectLater(
            () => call(admin, input(id: saved.id, small: url)),
            refusedWith(problem),
          );
        }
      }

      // The same as the large one is no small one, and neither is nothing.
      for (final small in ['rtsp://192.0.2.1/stream', '']) {
        final changed = await endpoints.admin.saveCamera(
          admin,
          input(id: saved.id, small: small),
        );
        expect(changed.smallSourceUrl, isNull);
      }
    });

    test('a web address must be valid and unique', () async {
      for (final slug in ['', 'Garden', 'a b', 'a/b', '-a', 'å']) {
        await expectLater(
          () => endpoints.admin.saveBirdhouse(
            admin,
            Birdhouse(name: 'New', slug: slug),
          ),
          refusedWith(InputProblem.slugInvalid),
          reason: slug,
        );
      }
      await expectLater(
        () => endpoints.admin.saveBirdhouse(
          admin,
          Birdhouse(name: 'New', slug: 'garden'),
        ),
        refusedWith(InputProblem.slugTaken),
      );
      // Saving a box under its own address is fine.
      await endpoints.admin.saveBirdhouse(admin, box.copyWith(name: 'Tree'));
    });

    test('a box shows its earlier days until that is turned off', () async {
      final added = await endpoints.admin.saveBirdhouse(
        admin,
        Birdhouse(name: 'New', slug: 'new'),
      );
      expect(added.showDayByDay, isTrue);
      await endpoints.admin.saveBirdhouse(
        admin,
        added.copyWith(showDayByDay: false),
      );
      final boxes = (await endpoints.admin.overview(admin)).boxes;
      expect(
        {for (final b in boxes) b.birdhouse.slug: b.birdhouse.showDayByDay},
        {'garden': true, 'new': false},
      );
    });

    test('each box has its own time between pictures', () async {
      expect(box.pictureIntervalMinutes, 5);
      for (final minutes in [-1, 1441]) {
        await expectLater(
          () => endpoints.admin.saveBirdhouse(
            admin,
            box.copyWith(pictureIntervalMinutes: minutes),
          ),
          refusedWith(InputProblem.pictureIntervalOutOfRange),
        );
      }
      for (final minutes in [0, 1440]) {
        final saved = await endpoints.admin.saveBirdhouse(
          admin,
          box.copyWith(pictureIntervalMinutes: minutes),
        );
        expect(saved.pictureIntervalMinutes, minutes);
      }
    });

    test('each box has its own choices for pictures', () async {
      final changed = box.copyWith(
        motionPictures: false,
        motionPictureSeconds: 5,
        keepAllDays: 3650,
        keepHourlyDays: 0,
      );
      final saved = await endpoints.admin.saveBirdhouse(admin, changed);
      expect(saved.toJson(), changed.toJson());
      for (final (wrong, problem) in [
        (
          box.copyWith(motionPictureSeconds: 4),
          InputProblem.motionIntervalOutOfRange,
        ),
        (box.copyWith(keepAllDays: 0), InputProblem.keepAllDaysOutOfRange),
        (
          box.copyWith(keepHourlyDays: -1),
          InputProblem.keepHourlyDaysOutOfRange,
        ),
      ]) {
        await expectLater(
          () => endpoints.admin.saveBirdhouse(admin, wrong),
          refusedWith(problem),
        );
      }
    });

    test('clips are off until the admin turns them on', () async {
      final first = await endpoints.admin.saveBirdhouse(admin, box);
      expect(first.recordClips, isFalse);
      final changed = first.copyWith(
        recordClips: true,
        clipSeconds: 60,
        clipPauseMinutes: 1,
        keepClipsDays: 3,
      );
      final saved = await endpoints.admin.saveBirdhouse(admin, changed);
      expect(saved.toJson(), changed.toJson());
      for (final (wrong, problem) in [
        (changed.copyWith(clipSeconds: 9), InputProblem.clipSecondsOutOfRange),
        (changed.copyWith(clipSeconds: 61), InputProblem.clipSecondsOutOfRange),
        (
          changed.copyWith(clipPauseMinutes: 0),
          InputProblem.clipPauseOutOfRange,
        ),
        (changed.copyWith(keepClipsDays: 0), InputProblem.keepClipsOutOfRange),
      ]) {
        await expectLater(
          endpoints.admin.saveBirdhouse(admin, wrong),
          refusedWith(problem),
        );
      }
    });

    test('one clip is deleted with its files, and the page is told', () async {
      final session = sessionBuilder.build();
      final camera = await addCamera(session, box, 'lid');
      final clips = [
        for (final hour in [1, 2])
          await Clip.db.insertRow(
            session,
            Clip(
              cameraId: camera.id!,
              startedAt: DateTime.utc(2027, 1, 1, hour),
              seconds: 20,
              fileKey: const Uuid().v4obj(),
            ),
          ),
      ];
      for (final clip in clips) {
        await pictureStore.saveClip(
          clip,
          makeVideo: (target) => target.writeAsBytes([1]),
          picture: Uint8List(1),
          thumbnail: Uint8List(1),
        );
      }
      final statuses = StreamIterator(
        endpoints.stream.watchStatus(sessionBuilder, 'garden'),
      );
      await statuses.moveNext();
      final before = statuses.current.pictureDeletions;

      await endpoints.admin.deleteClip(admin, clips[0].fileKey);
      await statuses.moveNext();
      expect(statuses.current.pictureDeletions, before + 1);
      await statuses.cancel();
      expect(await pictureStore.usedBytes(), 3);
      final left = await endpoints.clip.list(
        sessionBuilder,
        'garden',
        limit: 20,
      );
      expect(left.single.key, clips[1].fileKey);
    });

    test('one picture is deleted with its files, and no others', () async {
      final session = sessionBuilder.build();
      final camera = await addCamera(session, box, 'lid');
      final bytes = Uint8List.fromList([1]);
      for (final hour in [1, 2]) {
        final snapshot = await addSnapshot(
          session,
          camera,
          DateTime.utc(2027, 1, 1, hour),
        );
        await pictureStore.save(
          snapshot,
          picture: bytes,
          medium: bytes,
          thumbnail: bytes,
        );
      }
      Future<List<Picture>> pictures() => endpoints.snapshot.list(
        sessionBuilder,
        'garden',
        limit: 20,
        onlyMotion: false,
      );
      final [newest, oldest] = await pictures();
      expect(await pictureStore.usedBytes(), 6);

      final statuses = StreamIterator(
        endpoints.stream.watchStatus(sessionBuilder, 'garden'),
      );
      await statuses.moveNext();
      final before = statuses.current.pictureDeletions;

      // The second time, it is already gone.
      for (var i = 0; i < 2; i++) {
        await endpoints.admin.deletePicture(admin, newest.key);
        expect((await pictures()).map((p) => p.key), [oldest.key]);
        expect(await pictureStore.usedBytes(), 3);
      }
      await statuses.moveNext();
      expect(statuses.current.pictureDeletions, before + 1);

      await endpoints.admin.deleteCamera(admin, camera.id!);
      await statuses.moveNext();
      expect(statuses.current.pictureDeletions, before + 2);
      await statuses.cancel();
    });

    test('making a box private ends the status streams', () async {
      final statuses = StreamIterator(
        endpoints.stream.watchStatus(sessionBuilder, 'garden'),
      );
      expect(await statuses.moveNext(), isTrue);
      expect(statuses.current.viewers, 1);

      await endpoints.admin.saveBirdhouse(
        admin,
        box.copyWith(visibility: BirdhouseVisibility.private),
      );
      expect(await statuses.moveNext(), isFalse);
    });

    test('settings are saved, but not when they make no sense', () async {
      expect(
        (await endpoints.admin.settings(admin)).settings.diskAlertGigabytes,
        5,
      );
      for (final (wrong, problem) in [
        (
          AppSettings(diskAlertGigabytes: 0),
          InputProblem.diskAlertOutOfRange,
        ),
        (
          AppSettings(alertEmail: 'me', smtpHost: 'mail'),
          InputProblem.emailInvalid,
        ),
        (
          AppSettings(alertEmail: 'a@b.no\nBcc: c@d.no', smtpHost: 'mail'),
          InputProblem.emailInvalid,
        ),
        (AppSettings(alertEmail: 'a@b.no'), InputProblem.smtpHostInvalid),
        (
          AppSettings(alertEmail: 'a@b.no', smtpHost: 'https://mail'),
          InputProblem.smtpHostInvalid,
        ),
        (AppSettings(smtpPort: 0), InputProblem.smtpPortOutOfRange),
        (
          AppSettings(
            alertEmail: 'a@b.no',
            smtpHost: 'mail',
            smtpUsername: 'bird',
          ),
          InputProblem.smtpPasswordNeeded,
        ),
      ]) {
        await expectLater(
          () => endpoints.admin.changeSettings(admin, wrong),
          refusedWith(problem),
        );
      }
      await endpoints.admin.changeSettings(
        admin,
        AppSettings(diskAlertGigabytes: 7),
      );
      final changed = await endpoints.admin.changeSettings(
        admin,
        AppSettings(
          diskAlertGigabytes: 30,
          alertEmail: ' a@b.no ',
          smtpHost: 'mail',
          smtpUsername: ' ',
        ),
      );
      expect(changed.settings.alertEmail, 'a@b.no');
      expect(changed.settings.smtpUsername, isNull);
      expect(changed.hasSmtpPassword, isFalse);
      expect(changed.freeBytes, greaterThan(0));
      expect(changed.settings.diskAlertGigabytes, 30);
      expect(await AppSettings.db.count(sessionBuilder.build()), 1);
    });

    test('the mail password is kept, but not for another server', () async {
      AppSettings mail({String host = 'mail', String? username = 'bird'}) =>
          AppSettings(
            alertEmail: 'a@b.no',
            smtpHost: host,
            smtpUsername: username,
          );
      final session = sessionBuilder.build();
      Future<String?> stored() async =>
          (await AppSettings.db.findFirstRow(session))!.smtpPassword;

      final saved = await endpoints.admin.changeSettings(
        admin,
        mail(),
        smtpPassword: 'p@ss',
      );
      expect(saved.hasSmtpPassword, isTrue);
      expect(cameraPasswords(session).decrypt((await stored())!), 'p@ss');
      // What the browser gets.
      final sent = '${saved.toJsonForProtocol()}';
      expect(sent, isNot(contains('p@ss')));
      expect(sent, isNot(contains((await stored())!)));

      await endpoints.admin.changeSettings(admin, mail(), smtpPassword: '');
      expect(cameraPasswords(session).decrypt((await stored())!), 'p@ss');
      for (final call in [
        endpoints.admin.changeSettings,
        endpoints.admin.testAlert,
      ]) {
        await expectLater(
          () => call(admin, mail(host: 'other')),
          refusedWith(InputProblem.smtpPasswordNeeded),
        );
      }
      await endpoints.admin.changeSettings(admin, mail(username: null));
      expect(await stored(), isNull);
    });

    test('removing a box removes its cameras', () async {
      final saved = await endpoints.admin.saveCamera(admin, input());
      await endpoints.admin.deleteBirdhouse(admin, box.id!);
      expect(
        await Camera.db.findById(sessionBuilder.build(), saved.id),
        isNull,
      );
    });
  });
}
