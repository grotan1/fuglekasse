import 'dart:async';

import 'package:fuglekasse_server/src/cameras/camera_source.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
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
      box = await addBox(sessionBuilder.build(), 'garden', public: true);
    });

    CameraInput input({
      int? id,
      String url = 'rtsp://192.0.2.1/stream',
      String? username = 'bird',
      String? password,
    }) => CameraInput(
      id: id,
      birdhouseId: box.id!,
      name: 'Lid',
      enabled: true,
      sourceUrl: url,
      username: username,
      password: password,
    );

    Matcher refusedWith(String text) => throwsA(
      isA<InvalidInputException>().having(
        (e) => e.message,
        'message',
        contains(text),
      ),
    );

    test('every method refuses visitors and ordinary users', () async {
      final calls = <Future<Object?> Function(TestSessionBuilder)>[
        endpoints.admin.overview,
        (s) => endpoints.admin.saveBirdhouse(s, box),
        (s) => endpoints.admin.deleteBirdhouse(s, box.id!),
        (s) => endpoints.admin.saveCamera(s, input()),
        (s) => endpoints.admin.deleteCamera(s, 1),
        (s) => endpoints.admin.testCamera(s, input()),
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
      ]) {
        await expectLater(
          () => call(admin, elsewhere),
          refusedWith('password again'),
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
          refusedWith('must look like'),
          reason: url,
        );
      }
      await expectLater(
        () => endpoints.admin.testCamera(
          admin,
          input(url: 'rtsp://bird:secret@192.0.2.1/'),
        ),
        refusedWith('own fields'),
      );
    });

    test('a web address must be valid and unique', () async {
      for (final slug in ['', 'Garden', 'a b', 'a/b', '-a', 'å']) {
        await expectLater(
          () => endpoints.admin.saveBirdhouse(
            admin,
            Birdhouse(name: 'New', slug: slug),
          ),
          refusedWith('web address'),
          reason: slug,
        );
      }
      await expectLater(
        () => endpoints.admin.saveBirdhouse(
          admin,
          Birdhouse(name: 'New', slug: 'garden'),
        ),
        refusedWith('already uses'),
      );
      // Saving a box under its own address is fine.
      await endpoints.admin.saveBirdhouse(admin, box.copyWith(name: 'Tree'));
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
