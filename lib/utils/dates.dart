import '../l10n/l10n.dart';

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

/// 花费没有记录币种，统一按人民币显示，不随界面语言换符号。
const String currencySymbol = '¥';

String formatMoney(double value) {
  if (value == 0) return '${currencySymbol}0';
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
  return '$currencySymbol$buffer';
}

String predictionHint(AppLocalizations l10n, int days) =>
    days < 0 ? l10n.predictionPassed : l10n.predictionInDays(days);

String formatCostInput(double? cost) {
  if (cost == null) return '';
  if (cost == cost.roundToDouble()) return cost.toStringAsFixed(0);
  return cost
      .toStringAsFixed(2)
      .replaceAll(RegExp(r'0+$'), '')
      .replaceAll(RegExp(r'\.$'), '');
}
