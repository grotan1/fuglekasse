import 'dart:io';

import 'package:fuglekasse_server/src/cameras/frame_grabber.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/pictures/picture_store.dart';
import 'package:fuglekasse_server/src/pictures/save_picture.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given a box with earlier days', (sessionBuilder, endpoints) {
    late Session session;
    late Birdhouse box;
    late Camera lid;
    final day = DateTime.utc(2026, 5, 1);

    setUp(() async {
      session = sessionBuilder.build();
      box = await addBox(session, 'garden', public: true);
      lid = await addCamera(session, box, 'lid');
    });

    Future<DayHistory?> history({
      String slug = 'garden',
      DateTime? from,
      Duration length = const Duration(days: 1),
      int? cameraId,
    }) => endpoints.history.day(
      sessionBuilder,
      slug,
      from: from ?? day,
      to: (from ?? day).add(length),
      cameraId: cameraId,
    );

    Future<void> move(Camera camera, DateTime start, DateTime? end) =>
        MotionEvent.db.insertRow(
          session,
          MotionEvent(
            cameraId: camera.id!,
            startedAt: start,
            endedAt: end,
            peakChange: 2,
          ),
        );

    DateTime at(int hour, [int minute = 0]) =>
        day.add(Duration(hours: hour, minutes: minute));

    test('a hidden box looks the same as one that does not exist', () async {
      final secret = await addBox(session, 'secret');
      final hidden = await addCamera(session, secret, 'hidden');
      await addSnapshot(session, hidden, at(3));
      expect(await history(slug: 'secret'), isNull);
      expect(await history(slug: 'missing'), isNull);
      // Nor through another box.
      final other = (await history(cameraId: hidden.id))!;
      expect(other.cameras, isEmpty);
      expect(other.frames, isEmpty);
    });

    test('nothing is sent from a box where it is turned off', () async {
      await addSnapshot(session, lid, at(1));
      await Birdhouse.db.updateRow(session, box.copyWith(showDayByDay: false));
      expect(await history(), isNull);
      await Birdhouse.db.updateRow(session, box.copyWith(showDayByDay: true));
      expect((await history())!.frames, hasLength(1));
    });

    test('the pictures are spread evenly over the day', () async {
      for (final time in [
        at(-1),
        at(0),
        at(0, 4),
        at(0, 5),
        at(12),
        at(23, 59),
        at(24),
      ]) {
        await addSnapshot(session, lid, time);
      }
      final found = (await history())!;
      expect(found.frames.map((f) => f.takenAt), [
        at(0),
        at(0, 5),
        at(12),
        at(23, 59),
      ]);
      expect(found.frames.first.url, endsWith('-medium.jpg'));
    });

    test('each box has its own time between pictures in the film', () async {
      for (var minute = 0; minute < 60; minute++) {
        await addSnapshot(session, lid, at(3, minute));
      }
      expect((await history())!.frames, hasLength(12));
      for (final (every, count) in [
        (FilmInterval.every15Minutes, 4),
        (FilmInterval.every2Minutes, 30),
        (FilmInterval.everyMinute, 60),
      ]) {
        await Birdhouse.db.updateRow(
          session,
          box.copyWith(filmInterval: every),
        );
        final found = (await history())!;
        expect(found.frames, hasLength(count));
        expect(found.hours[3], 0, reason: 'the chart uses all the pictures');
      }
    });

    test('hours without pictures are unknown, and not quiet', () async {
      for (final hour in [0, 1, 3]) {
        await addSnapshot(session, lid, at(hour, 10));
      }
      await move(lid, at(1, 5), at(1, 6));
      await move(lid, at(4, 5), at(4, 5));
      await move(lid, at(-1, 50), at(0, 1));
      final hours = (await history())!.hours;
      expect(hours, hasLength(24));
      expect(hours.take(6), [2, 2, null, 0, 1, null]);

      // Then an hour without pictures says nothing.
      await Birdhouse.db.updateRow(
        session,
        box.copyWith(pictureIntervalMinutes: 0),
      );
      expect((await history())!.hours.take(6), [2, 2, 0, 0, 1, 0]);
    });

    test('movement is still shown when the pictures are removed', () async {
      await move(lid, at(7), at(7));
      final found = (await history())!;
      expect(found.frames, isEmpty);
      expect(found.hours[7], 1);
      expect(found.hours, isNot(contains(null)));
    });

    test('hours that have not come yet are left out', () async {
      final now = DateTime.now().toUtc();
      final from = now.subtract(const Duration(hours: 2, minutes: 30));
      await addSnapshot(session, lid, from);
      await addSnapshot(session, lid, from.add(const Duration(hours: 1)));
      // Nothing yet in the hour that is going on.
      expect((await history(from: from))!.hours, [0, 0]);
      await move(lid, now.subtract(const Duration(minutes: 2)), null);
      expect((await history(from: from))!.hours, [0, 0, 3]);
      // A day that has not begun.
      await addSnapshot(session, lid, now.add(const Duration(hours: 3)));
      for (final minutes in [30, 90, 150]) {
        final later = now.add(Duration(minutes: minutes));
        expect((await history(from: later))!.hours, [], reason: '$minutes');
      }
    });

    test('each camera has its own day', () async {
      final side = await addCamera(session, box, 'side');
      await addCamera(session, box, 'new');
      await addSnapshot(session, lid, at(1));
      await addSnapshot(session, side, at(2));
      final found = (await history())!;
      expect(found.cameras.map((c) => c.name), ['lid', 'side']);
      expect(found.cameraId, lid.id);
      final other = (await history(cameraId: side.id))!;
      expect(other.cameraId, side.id);
      expect(other.frames.single.takenAt, at(2));
    });

    test('a camera that did not look for movement says so', () async {
      await Camera.db.updateRow(session, lid.copyWith(motionEnabled: false));
      await addSnapshot(session, lid, at(1));
      expect((await history())!.watchedMovement, isFalse);
      await move(lid, at(2), at(2));
      expect((await history())!.watchedMovement, isTrue);
    });

    test('nobody can ask for more than a day', () async {
      await addSnapshot(session, lid, at(1));
      await addSnapshot(session, lid, at(26));
      final found = (await history(length: const Duration(days: 900)))!;
      expect(found.frames, hasLength(1));
      expect(found.hours, hasLength(25));
      expect((await history(length: const Duration(days: -1)))!.hours, []);
    });

    test('a picture is saved in every size', () async {
      final folder = await Directory.systemTemp.createTemp('fuglekasse_test');
      addTearDown(() => folder.delete(recursive: true));
      final store = PictureStore(folder);
      final large = await Process.run('ffmpeg', [
        ...['-v', 'error', '-f', 'lavfi', '-i', 'testsrc2=s=1920x1080'],
        ...['-frames:v', '1', '-f', 'mjpeg', 'pipe:1'],
      ], stdoutEncoding: null);
      await savePicture(
        session,
        store,
        cameraId: lid.id!,
        jpeg: large.stdout,
        takenAt: day,
      );
      final saved = (await Snapshot.db.findFirstRow(session))!;
      Future<int> width(PictureSize size) async =>
          jpegWidth((await store.read(saved, size: size))!);
      expect(await width(PictureSize.full), 1920);
      expect(await width(PictureSize.medium), 960);
      expect(await width(PictureSize.small), 320);
      // Never made larger.
      final small = (await store.read(saved, size: PictureSize.small))!;
      expect(jpegWidth(await shrinkJpeg(small, width: 960)), 320);
    });
  });
}

/// Reads the width out of a JPEG file.
int jpegWidth(List<int> jpeg) {
  var i = 2;
  while (jpeg[i + 1] < 0xC0 || jpeg[i + 1] > 0xC2) {
    i += 2 + (jpeg[i + 2] << 8) + jpeg[i + 3];
  }
  return (jpeg[i + 7] << 8) + jpeg[i + 8];
}
