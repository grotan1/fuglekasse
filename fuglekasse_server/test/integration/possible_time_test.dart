import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given a box with a picture and a clip', (
    sessionBuilder,
    endpoints,
  ) {
    // The first and last times that Dart knows.
    final first = DateTime.fromMillisecondsSinceEpoch(
      -8640000000000000,
      isUtc: true,
    );
    final last = DateTime.fromMillisecondsSinceEpoch(
      8640000000000000,
      isUtc: true,
    );

    setUp(() async {
      final session = sessionBuilder.build();
      final box = await addBox(session, 'garden', public: true);
      final camera = await addCamera(session, box, 'lid');
      final time = DateTime.now().toUtc().subtract(const Duration(hours: 1));
      await addSnapshot(session, camera, time);
      await Clip.db.insertRow(
        session,
        Clip(
          cameraId: camera.id!,
          startedAt: time,
          seconds: 20,
          fileKey: const Uuid().v4obj(),
        ),
      );
    });

    test('pictures and clips can be asked for before any time', () async {
      Future<List<int>> before(DateTime time) async => [
        (await endpoints.snapshot.list(
          sessionBuilder,
          'garden',
          limit: 5,
          onlyMotion: false,
          before: time,
        )).length,
        (await endpoints.clip.list(
          sessionBuilder,
          'garden',
          limit: 5,
          before: time,
        )).length,
      ];
      expect(await before(first), [0, 0]);
      expect(await before(last), [1, 1]);
    });

    test('pictures can be asked for within any time', () async {
      Future<int> within(Duration age) async => (await endpoints.snapshot.list(
        sessionBuilder,
        'garden',
        limit: 5,
        onlyMotion: false,
        within: age,
      )).length;
      const longest = Duration(microseconds: 0x7fffffffffffffff);
      expect(await within(longest), 1);
      expect(await within(-longest), 0);
      expect(await within(const Duration(hours: 2)), 1);
      expect(await within(const Duration(minutes: 30)), 0);
    });

    test('a day can be at any time', () async {
      for (final (from, to) in [
        (first, first),
        (first, last),
        (last, last),
        (last, first),
      ]) {
        final day = await endpoints.history.day(
          sessionBuilder,
          'garden',
          from: from,
          to: to,
        );
        expect(day!.frames, isEmpty);
      }
    });
  });
}
