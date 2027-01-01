import '../generated/protocol.dart';

/// How many minutes something moved in each hour from [from] to [to].
///
/// A minute counts when something moved at any time in it. Short visits then
/// show, which they would not if only their own seconds were added up.
List<int> minutesWithMovement(
  Iterable<MotionEvent> events, {
  required DateTime from,
  required DateTime to,
  required DateTime now,
}) {
  final moved = <int>{};
  final end = to.isBefore(now) ? to : now;
  for (final MotionEvent(:startedAt, :endedAt) in events) {
    final first = startedAt.isBefore(from) ? from : startedAt;
    // Null while it is still going on.
    final last = endedAt == null || endedAt.isAfter(end) ? end : endedAt;
    if (last.isBefore(first)) continue;
    for (
      var minute = first.difference(from).inMinutes;
      minute <= last.difference(from).inMinutes;
      minute++
    ) {
      moved.add(minute);
    }
  }
  final hours = List.filled(hoursBetween(from, to), 0);
  for (final minute in moved) {
    // The end itself belongs to the next day.
    if (minute ~/ 60 < hours.length) hours[minute ~/ 60]++;
  }
  return hours;
}

/// 24, apart from when the clocks change.
int hoursBetween(DateTime from, DateTime to) =>
    (to.difference(from).inMinutes / 60).ceil();
