import 'dart:typed_data';

import 'package:fuglekasse_server/src/clips/clip_cutter.dart';
import 'package:fuglekasse_server/src/clips/mp4_splitter.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2027, 5);
  DateTime at(int second) => start.add(Duration(seconds: second));

  /// Gets a part of the video every other second. Returns which seconds each clip
  /// is from, when something moves in those where [movesAt] is true.
  List<(int, int)> run(
    int seconds,
    bool Function(int second) movesAt, {
    int longest = 20,
    int pause = 5,
  }) {
    final cutter = ClipCutter((
      longest: Duration(seconds: longest),
      pause: Duration(minutes: pause),
    ));
    final clips = <(int, int)>[];
    var parts = <int>[];
    for (var t = 0; t < seconds; t++) {
      if (t.isEven) {
        // Each part is known by when it ends.
        final part = Uint8List(4)..buffer.asByteData().setUint32(0, t);
        if (cutter.onVideo(at(t), part)) {
          parts.add(t);
          if (!cutter.isRecording) {
            expect(cutter.from, at(parts.first - 2));
            clips.add((parts.first - 2, parts.last));
          }
        }
      }
      if (movesAt(t)) {
        if (cutter.onMovement(at(t)) case final earlier?) {
          parts = [for (final p in earlier) p.buffer.asByteData().getUint32(0)];
        }
      }
      // No part is missing or comes twice.
      for (var i = 1; i < parts.length; i++) {
        expect(parts[i], parts[i - 1] + 2);
      }
    }
    return clips;
  }

  group('A clip', () {
    test('starts before the movement and ends after it', () {
      expect(run(100, (t) => t >= 31 && t <= 35), [(26, 40)]);
    });

    test('is not longer than the admin has chosen', () {
      expect(run(100, (t) => t >= 31, longest: 20), [(26, 46)]);
      expect(run(100, (t) => t >= 31, longest: 60), [(26, 86)]);
    });

    test('has the right length when the video comes unevenly', () {
      for (final late in [-100, 100]) {
        final cutter = ClipCutter((
          longest: const Duration(seconds: 20),
          pause: const Duration(minutes: 5),
        ));
        cutter.onVideo(start, Uint8List(1));
        cutter.onMovement(start);
        var parts = 0;
        while (cutter.isRecording) {
          final uneven = Duration(milliseconds: parts.isEven ? late : 0);
          cutter.onMovement(at(++parts * 2));
          cutter.onVideo(at(parts * 2).add(uneven), Uint8List(1));
        }
        expect(parts, 10);
      }
    });

    test('is not made again until the pause is over', () {
      expect(
        run(700, (t) => t >= 31, pause: 5).map((clip) => clip.$1),
        [26, 326, 626],
      );
    });

    test('goes on if the movement stops for a moment', () {
      expect(run(100, (t) => t == 31 || t == 35 || t == 39), [(26, 44)]);
    });

    test('is not made when nothing moves, or before there is video', () {
      expect(run(100, (t) => false), isEmpty);
      final cutter = ClipCutter((
        longest: const Duration(seconds: 20),
        pause: const Duration(minutes: 5),
      ));
      expect(cutter.onMovement(start), isNull);
      cutter.onVideo(at(1), Uint8List(1));
      expect(cutter.onMovement(at(1)), isNotNull, reason: 'no clip was lost');
    });

    test('has the movement when the parts of the video are long', () {
      final cutter = ClipCutter((
        longest: const Duration(seconds: 20),
        pause: const Duration(minutes: 5),
      ));
      cutter.onVideo(at(0), Uint8List(1));
      cutter.onVideo(at(10), Uint8List(1));
      expect(cutter.onMovement(at(18)), isEmpty);
      expect(cutter.onVideo(at(20), Uint8List(1)), isTrue);
      expect(cutter.from, at(10));
    });

    test('has nothing from before the video was lost', () {
      final cutter = ClipCutter((
        longest: const Duration(seconds: 20),
        pause: const Duration(minutes: 5),
      ));
      cutter.onVideo(at(1), Uint8List(1));
      cutter.onLost();
      expect(cutter.onMovement(at(2)), isNull);
      cutter.onVideo(at(3), Uint8List(1));
      expect(cutter.onMovement(at(3)), hasLength(1));
      expect(cutter.from, at(3));
    });
  });

  group('Fragmented MP4', () {
    Uint8List box(String name, int size) => Uint8List(size)
      ..buffer.asByteData().setUint32(0, size)
      ..setAll(4, name.codeUnits);
    final video = [
      box('ftyp', 24),
      box('moov', 300),
      for (final size in [50, 8, 1000]) ...[box('moof', 90), box('mdat', size)],
      box('mfra', 40),
    ].expand((b) => b).toList();

    test('is split the same way however it arrives', () async {
      for (final size in [1, 3, 7, 8, 100, 333, video.length]) {
        final parts = await Stream.fromIterable([
          for (var i = 0; i < video.length; i += size)
            video.sublist(i, (i + size).clamp(0, video.length)),
        ]).transform(const Mp4Splitter()).toList();
        expect(parts.map((p) => p.isHeader), [true, false, false, false]);
        expect(parts.map((p) => p.bytes.length), [324, 140, 98, 1090]);
        expect(
          parts.expand((p) => p.bytes),
          video.take(video.length - 40),
          reason: 'in pieces of $size',
        );
      }
    });

    test('something else is refused', () {
      expect(
        Stream<List<int>>.value(
          Uint8List(20),
        ).transform(const Mp4Splitter()).toList(),
        throwsFormatException,
      );
    });
  });
}
