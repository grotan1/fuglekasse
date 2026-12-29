const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// The time in the visitor's own time zone, with the date if it is not today.
String formatTime(DateTime time) {
  final local = time.toLocal();
  final now = DateTime.now();
  String two(int number) => '$number'.padLeft(2, '0');

  final clock = '${two(local.hour)}:${two(local.minute)}';
  if (local.year == now.year && local.month == now.month && local.day == now.day) return clock;
  final year = local.year == now.year ? '' : ' ${local.year}';
  return '${local.day} ${_months[local.month - 1]}$year $clock';
}

String formatPercent(double percent) => '${percent.toStringAsFixed(2)} %';
