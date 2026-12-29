const _months = ['jan.', 'feb.', 'mars', 'april', 'mai', 'juni', 'juli', 'aug.', 'sep.', 'okt.', 'nov.', 'des.'];

/// A short time for lists, such as "19:40" or "28. des. 19:40".
String formatTime(DateTime time) => _join(time, ' ');

/// A time inside a sentence, such as "kl. 19:40" or "28. des. kl. 19:40".
String formatWhen(DateTime time) => _join(time, ' kl. ');

/// The time in the visitor's own time zone, with the date if it is not today.
String _join(DateTime time, String separator) {
  final local = time.toLocal();
  final now = DateTime.now();
  String two(int number) => '$number'.padLeft(2, '0');

  final today = local.year == now.year && local.month == now.month && local.day == now.day;
  final year = local.year == now.year ? '' : ' ${local.year}';
  final date = today ? '' : '${local.day}. ${_months[local.month - 1]}$year';
  final clock = '${two(local.hour)}:${two(local.minute)}';
  return '$date$separator$clock'.trimLeft();
}

/// A number with a decimal comma.
String formatNumber(num number) => '$number'.replaceAll('.', ',');

String formatBytes(int bytes) {
  final megabytes = bytes / (1000 * 1000);
  final (size, unit) = megabytes < 1000 ? (megabytes, 'MB') : (megabytes / 1000, 'GB');
  return '${size.toStringAsFixed(1).replaceAll('.', ',')} $unit';
}
