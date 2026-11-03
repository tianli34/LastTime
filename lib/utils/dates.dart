const List<String> _weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime todayOnly([DateTime? now]) => dateOnly(now ?? DateTime.now());

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _two(int value) => value.toString().padLeft(2, '0');

String isoDate(DateTime date) =>
    '${date.year}-${_two(date.month)}-${_two(date.day)}';

DateTime parseIsoDate(String value) {
  final parts = value.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

String weekdayLabel(DateTime date) => _weekdays[(date.weekday - 1) % 7];

String monthDay(DateTime date) => '${date.month}月${date.day}日';

String fullDate(DateTime date) => '${date.year}年${date.month}月${date.day}日';

String shortDate(DateTime date) => '${date.month}.${date.day}';

String yearMonth(DateTime date) => '${date.year}年${date.month}月';

String dateWithWeekday(DateTime date) =>
    '${fullDate(date)} · ${weekdayLabel(date)}';

String greetingDate(DateTime date) =>
    '${monthDay(date)} · ${weekdayLabel(date)}';

String relativeDay(DateTime date, DateTime today) {
  final diff = daysBetween(date, today);
  if (diff == 0) return '今天';
  if (diff == 1) return '昨天';
  if (diff > 1) return '$diff 天前';
  return monthDay(date);
}

String formatMoney(double value) {
  if (value == 0) return '¥0';
  final isWhole = value == value.roundToDouble();
  var fixed = isWhole ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  if (!isWhole) {
    fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
  final parts = fixed.split('.');
  final intPart = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buffer.write(',');
    buffer.write(intPart[i]);
  }
  if (parts.length > 1) buffer.write('.${parts[1]}');
  return '¥$buffer';
}

String formatDays(num days) {
  final rounded = days.round();
  return '$rounded 天';
}

String predictionHint(int days) {
  if (days > 1) return '大约 $days 天后';
  if (days == 1) return '大约明天';
  if (days == 0) return '大约今天';
  return '已到预计时间';
}

String formatCostInput(double? cost) {
  if (cost == null) return '';
  if (cost == cost.roundToDouble()) return cost.toStringAsFixed(0);
  return cost
      .toStringAsFixed(2)
      .replaceAll(RegExp(r'0+$'), '')
      .replaceAll(RegExp(r'\.$'), '');
}
