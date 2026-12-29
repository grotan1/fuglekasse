import 'dart:typed_data';

import 'package:fuglekasse_server/src/motion/jpeg_splitter.dart';
import 'package:fuglekasse_server/src/motion/motion_tracker.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2027, 5);

  /// Measures twice a second. [changedAt] gives the change at each second.
  /// Returns what happened and when, in seconds.
  List<(double, String)> run(
    double seconds,
    double Function(double second) changedAt,
  ) {
    final tracker = MotionTracker(
      limit: 0.5,
      pictureInterval: const Duration(minutes: 1),
      start: start,
    );
    final result = <(double, String)>[];
    for (var t = 0.0; t < seconds; t += 0.5) {
      final time = start.add(Duration(milliseconds: (t * 1000).round()));
      final change = tracker.add(time, changedAt(t));
      if (change != null) result.add((t, change.name));
      if (tracker.takePicture(time)) result.add((t, 'picture'));
    }
    return result;
  }

  bool between(double t, double from, double to) => t >= from && t < to;

  test('noise is not movement', () {
    expect(run(600, (t) => 0.2), isEmpty);
  });

  test('a single flicker is not movement', () {
    expect(run(60, (t) => t == 10 ? 5 : 0.1), isEmpty);
  });

  test('movement starts, gives a picture and ends', () {
    expect(run(120, (t) => between(t, 10, 15) ? 2 : 0.1), [
      (10.5, 'started'),
      (10.5, 'picture'),
      // The last movement was at 14.5.
      (44.5, 'ended'),
    ]);
  });

  test('short breaks do not split the movement', () {
    final result = run(
      200,
      (t) => between(t, 10, 100) && t % 20 < 3 ? 2 : 0.1,
    );
    expect(result.where((r) => r.$2 == 'started'), hasLength(1));
    expect(result.where((r) => r.$2 == 'ended'), hasLength(1));
  });

  test('a light change is ignored until the picture has settled', () {
    double lamp(double t) => switch (t) {
      10 => 95,
      > 10 && < 14 => 8,
      _ => 0.1,
    };
    expect(run(60, lamp), isEmpty);
    // A bird that is still there afterwards is found.
    expect(
      run(20, (t) => t == 10 ? 95 : (t > 10 ? 2 : 0.1)).first,
      (15.5, 'started'),
    );
  });

  test('a full day of movement gives at most one picture a minute', () {
    final day = const Duration(days: 1).inSeconds.toDouble();
    int pictures(double Function(double) changedAt) =>
        run(day, changedAt).where((r) => r.$2 == 'picture').length;
    expect(pictures((t) => 2), 1440);
    // Also when it stops and starts all the time.
    expect(pictures((t) => t % 32 < 2 ? 2 : 0.1), lessThanOrEqualTo(1440));
  });

  test('pictures are split wherever the data is cut', () async {
    const pictures = [
      [0xFF, 0xD8, 1, 0xFF, 0x00, 2, 0xFF, 0xD9],
      [0xFF, 0xD8, 3, 0xFF, 0xD9],
    ];
    final all = pictures.expand((p) => p).toList();
    for (var size = 1; size <= all.length; size++) {
      final parts = [
        for (var i = 0; i < all.length; i += size)
          Uint8List.fromList(all.sublist(i, (i + size).clamp(0, all.length))),
      ];
      expect(
        await const JpegSplitter().bind(Stream.fromIterable(parts)).toList(),
        pictures,
        reason: 'parts of $size',
      );
    }
  });
}
