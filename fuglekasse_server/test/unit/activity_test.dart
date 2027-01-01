import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/history/activity.dart';
import 'package:test/test.dart';

void main() {
  final from = DateTime.utc(2027, 5, 1, 22);

  /// Hours, minutes and seconds after [from].
  DateTime at(int hours, [int minutes = 0, int seconds = 0]) => from.add(
    Duration(hours: hours, minutes: minutes, seconds: seconds),
  );
  MotionEvent event(DateTime start, DateTime? end) =>
      MotionEvent(cameraId: 1, startedAt: start, endedAt: end, peakChange: 1);

  List<int> count(List<MotionEvent> events, {int hours = 24, DateTime? now}) =>
      minutesWithMovement(
        events,
        from: from,
        to: at(hours),
        now: now ?? at(1000),
      );

  test('a minute counts once, however much happens in it', () {
    final hours = count([
      event(at(3, 10, 5), at(3, 10, 5)),
      event(at(3, 10, 40), at(3, 10, 50)),
      event(at(3, 59, 50), at(4, 0, 10)),
    ]);
    expect(hours, hasLength(24));
    expect(hours[3], 2);
    expect(hours[4], 1);
    expect(hours.reduce((a, b) => a + b), 3);
  });

  test('a whole hour is 60 minutes', () {
    expect(count([event(at(5), at(5, 59, 59))])[5], 60);
  });

  test('only what is inside the day counts', () {
    final hours = count([
      event(at(-1), at(0, 1)),
      event(at(23, 58), at(25)),
      event(at(-5), at(-4)),
      event(at(24), at(24, 5)),
    ]);
    expect(hours.first, 2);
    expect(hours.last, 2);
    expect(hours.reduce((a, b) => a + b), 4);
  });

  test('movement that is still going on lasts until now', () {
    final hours = count([event(at(2, 50), null)], now: at(3, 4, 30));
    expect(hours.sublist(2, 5), [10, 5, 0]);
  });

  test('a day has 23 or 25 hours when the clocks change', () {
    expect(count([], hours: 23), hasLength(23));
    expect(count([event(at(24, 30), at(24, 31))], hours: 25)[24], 2);
  });
}
