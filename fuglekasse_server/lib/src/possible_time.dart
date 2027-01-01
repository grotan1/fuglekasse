/// Returns [time], or the nearest one that a picture can be from.
///
/// Strangers can ask for any time, and PostgreSQL fails on those that are
/// hundreds of thousands of years away.
DateTime possibleTime(DateTime time) => time.isBefore(_first)
    ? _first
    : time.isAfter(_last)
    ? _last
    : time.toUtc();

final _first = DateTime.utc(2000);
final _last = DateTime.utc(3000);

/// The time [age] ago, or the nearest one that a picture can be from.
DateTime possibleTimeAgo(Duration age) {
  // A longer time could not be counted back from now.
  final possible = age.isNegative
      ? Duration.zero
      : age > _longestAge
      ? _longestAge
      : age;
  return possibleTime(DateTime.now().subtract(possible));
}

const _longestAge = Duration(days: 365 * 1000);
