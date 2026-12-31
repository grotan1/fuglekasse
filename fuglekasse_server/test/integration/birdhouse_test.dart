import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given public and private bird boxes', (
    sessionBuilder,
    endpoints,
  ) {
    late Birdhouse garden;
    late Camera lid;
    late Camera hidden;

    setUp(() async {
      final session = sessionBuilder.build();
      garden = await addBox(session, 'garden', public: true);
      final secret = await addBox(session, 'secret');
      await addCamera(session, garden, 'old', enabled: false);
      lid = await addCamera(session, garden, 'lid');
      hidden = await addCamera(session, secret, 'hidden');
    });

    test('a zero character in the address is just an unknown box', () async {
      expect(
        await endpoints.birdhouse.getBySlug(sessionBuilder, 'garden\x00'),
        isNull,
      );
      expect(await endpoints.stream.open(sessionBuilder, '\x00'), isNull);
    });

    test('visitors only see public boxes in the list', () async {
      final boxes = await endpoints.birdhouse.list(sessionBuilder);
      expect(boxes.map((b) => b.birdhouse.slug), ['garden']);
      expect(boxes.single.hasCamera, isTrue);
    });

    test('visitors can open a public box', () async {
      final box = await endpoints.birdhouse.getBySlug(sessionBuilder, 'garden');
      expect(box?.name, 'garden');
    });

    test('a private box looks the same as one that does not exist', () async {
      await addSnapshot(sessionBuilder.build(), hidden, DateTime.now());
      for (final slug in ['secret', 'missing']) {
        expect(
          await endpoints.birdhouse.getBySlug(sessionBuilder, slug),
          isNull,
        );
        expect(await endpoints.stream.open(sessionBuilder, slug), isNull);
        expect(
          await endpoints.snapshot.list(
            sessionBuilder,
            slug,
            limit: 20,
            onlyMotion: false,
          ),
          isEmpty,
        );
        expect(
          await endpoints.stream.watchStatus(sessionBuilder, slug).toList(),
          isEmpty,
        );
      }
    });

    test('the stream comes from the camera that is in use', () async {
      final stream = await endpoints.stream.open(sessionBuilder, 'garden');
      expect(stream?.hlsUrl, endsWith('/lid/index.m3u8'));
    });

    test('visitors can choose between the cameras in use', () async {
      final session = sessionBuilder.build();
      final entrance = await addCamera(
        session,
        garden,
        'entrance',
        online: true,
      );
      Future<String?> open([int? cameraId]) async =>
          (await endpoints.stream.open(
            sessionBuilder,
            'garden',
            cameraId: cameraId,
          ))?.hlsUrl;

      expect(await open(lid.id), endsWith('/lid/index.m3u8'));
      expect(await open(entrance.id), endsWith('/entrance/index.m3u8'));
      // The first one is not online.
      expect(await open(), endsWith('/entrance/index.m3u8'));
      // Not through the page of another box.
      expect(await open(hidden.id), isNull);

      final status = await endpoints.stream
          .watchStatus(sessionBuilder, 'garden')
          .first;
      expect(status.cameras.map((c) => c.name), ['lid', 'entrance']);
      expect(status.cameras.map((c) => c.online), [false, true]);

      for (final camera in [lid, entrance, hidden]) {
        await addSnapshot(session, camera, DateTime.now());
      }
      Future<List<String>> pictures({int? cameraId}) async => [
        for (final picture in await endpoints.snapshot.list(
          sessionBuilder,
          'garden',
          limit: 20,
          onlyMotion: false,
          cameraId: cameraId,
        ))
          picture.cameraName,
      ];
      expect(await pictures(), unorderedEquals(['lid', 'entrance']));
      expect(await pictures(cameraId: lid.id), ['lid']);
      expect(await pictures(cameraId: hidden.id), isEmpty);
    });

    test('a box without a camera in use has no stream', () async {
      final session = sessionBuilder.build();
      await Camera.db.deleteRow(session, lid);
      expect(await endpoints.stream.open(sessionBuilder, 'garden'), isNull);
    });

    test('pictures come newest first, and can be limited in time', () async {
      final session = sessionBuilder.build();
      final now = DateTime.now().toUtc();
      for (final hours in [1, 7, 3]) {
        await addSnapshot(session, lid, now.subtract(Duration(hours: hours)));
      }
      Future<List<int>> ages({
        int limit = 20,
        Duration? within,
        DateTime? before,
        bool onlyMotion = false,
      }) async => [
        for (final picture in await endpoints.snapshot.list(
          sessionBuilder,
          'garden',
          limit: limit,
          within: within,
          before: before,
          onlyMotion: onlyMotion,
        ))
          now.difference(picture.takenAt).inHours,
      ];

      expect(await ages(), [1, 3, 7]);
      expect(await ages(onlyMotion: true), isEmpty);
      final event = await MotionEvent.db.insertRow(
        session,
        MotionEvent(cameraId: lid.id!, startedAt: now, peakChange: 2),
      );
      final third = (await Snapshot.db.find(
        session,
        orderBy: (t) => t.takenAt.desc(),
      ))[1];
      await Snapshot.db.updateRow(
        session,
        third.copyWith(motionEventId: event.id),
      );
      expect(await ages(onlyMotion: true), [3]);
      expect(await ages(limit: 2), [1, 3]);
      expect(await ages(within: const Duration(hours: 5)), [1, 3]);
      expect(
        await ages(before: now.subtract(const Duration(hours: 2))),
        [3, 7],
      );
    });
  });
}
