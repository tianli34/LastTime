import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/utils/dates.dart';

void main() {
  test('日期差跨月跨年正确', () {
    expect(daysBetween(DateTime(2026, 1, 31), DateTime(2026, 2, 1)), 1);
    expect(daysBetween(DateTime(2025, 12, 31), DateTime(2026, 1, 1)), 1);
    expect(daysBetween(DateTime(2024, 2, 28), DateTime(2024, 3, 1)), 2);
  });

  test('ISO 日期往返', () {
    expect(isoDate(DateTime(2026, 1, 5)), '2026-01-05');
    expect(parseIsoDate('2026-01-05'), DateTime(2026, 1, 5));
  });

  test('相对日期', () {
    final today = DateTime(2026, 11, 1);
    expect(relativeDay(DateTime(2026, 11, 1), today), '今天');
    expect(relativeDay(DateTime(2026, 10, 31), today), '昨天');
    expect(relativeDay(DateTime(2026, 10, 9), today), '23 天前');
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
    expect(predictionHint(15), '大约 15 天后');
    expect(predictionHint(1), '大约明天');
    expect(predictionHint(0), '大约今天');
    expect(predictionHint(-3), '已到预计时间');
  });
}
