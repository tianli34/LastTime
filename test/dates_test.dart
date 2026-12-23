import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:last_time/l10n/l10n.dart';
import 'package:last_time/utils/dates.dart';

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));
  final en = lookupAppLocalizations(const Locale('en'));

  // 应用里由 flutter_localizations 负责加载，纯 Dart 测试要自己来。
  setUpAll(initializeDateFormatting);

  test('日期差跨月跨年正确', () {
    expect(daysBetween(DateTime(2026, 1, 31), DateTime(2026, 2, 1)), 1);
    expect(daysBetween(DateTime(2025, 12, 31), DateTime(2026, 1, 1)), 1);
    expect(daysBetween(DateTime(2024, 2, 28), DateTime(2024, 3, 1)), 2);
  });

  test('ISO 日期往返', () {
    expect(isoDate(DateTime(2026, 1, 5)), '2026-01-05');
    expect(parseIsoDate('2026-01-05'), DateTime(2026, 1, 5));
  });

  test('日期按界面语言显示', () {
    final date = DateTime(2026, 11, 1);
    expect(zh.monthDayWeekday(date, date), '11月1日 · 周日');
    expect(zh.fullDateWeekday(date, date), '2026年11月1日 · 周日');
    expect(zh.shortDate(date), '11.1');
    expect(zh.monthShort(date), '11月');
    expect(zh.weekdayNarrow(date), '日');
    expect(zh.lastTimeOn(date), '上次 11月1日');
    expect(zh.busiestMonth(date), '记录最多的是 11 月');

    expect(en.monthDayWeekday(date, date), 'Sun, Nov 1');
    expect(en.fullDateWeekday(date, date), 'Sun, Nov 1, 2026');
    expect(en.shortDate(date), '11/1');
    expect(en.monthShort(date), 'Nov');
    expect(en.weekdayNarrow(date), 'S');
    expect(en.lastTimeOn(date), 'Last Nov 1');
    expect(en.busiestMonth(date), 'November had the most records');
  });

  test('英文区分单复数', () {
    expect(en.daysCount(1), '1 day');
    expect(en.daysCount(30), '30 days');
    expect(en.itemsAndRecords(1, 0), '1 item · 0 records');
    expect(en.yearHeroSummary(1, 1), 'You made 1 record on 1 day this year.');
  });

  test('金额格式', () {
    expect(formatMoney(0), '¥0');
    expect(formatMoney(48), '¥48');
    expect(formatMoney(12.5), '¥12.5');
    expect(formatMoney(3200), '¥3,200');
    expect(formatMoney(1234567.89), '¥1,234,567.89');
  });

  test('金额输入回显', () {
    expect(formatCostInput(null), '');
    expect(formatCostInput(48), '48');
    expect(formatCostInput(12.5), '12.5');
    expect(formatCostInput(12), '12');
  });

  test('预测文案', () {
    expect(predictionHint(zh, 15), '大约 15 天后');
    expect(predictionHint(zh, 1), '大约明天');
    expect(predictionHint(zh, 0), '大约今天');
    expect(predictionHint(zh, -3), '已到预计时间');

    expect(predictionHint(en, 15), 'in about 15 days');
    expect(predictionHint(en, 1), 'around tomorrow');
    expect(predictionHint(en, 0), 'around today');
    expect(predictionHint(en, -3), 'due now');
  });
}
