import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/models/item.dart';
import 'package:last_time/models/item_record.dart';
import 'package:last_time/models/year_report.dart';

Item _item(int id, String name) {
  return Item(
    id: id,
    name: name,
    emoji: '📌',
    colorValue: 0xFFC2704F,
    category: '其他',
    createdAt: DateTime(2025, 1, 1),
  );
}

ItemRecord _record(
  int itemId,
  DateTime date, {
  double? cost,
}) {
  return ItemRecord(
    itemId: itemId,
    date: date,
    cost: cost,
    createdAt: date,
  );
}

void main() {
  final items = [_item(1, '旅行'), _item(2, '理发')];
  final records = [
    _record(1, DateTime(2025, 12, 31), cost: 999),
    _record(1, DateTime(2026, 1, 3), cost: 1000),
    _record(1, DateTime(2026, 1, 3)),
    _record(1, DateTime(2026, 7, 20), cost: 500),
    _record(2, DateTime(2026, 7, 21), cost: 30),
  ];

  test('年度报告聚合次数、天数、花费与去年对比', () {
    final report = YearReport.build(
      year: 2026,
      items: items,
      records: records,
    );

    expect(report.totalCount, 4);
    expect(report.activeDays, 3);
    expect(report.itemCount, 2);
    expect(report.totalCost, 1530);
    expect(report.previousYearCount, 1);
    expect(report.changeFromPreviousYear, 3);
    expect(report.monthCounts[0], 2);
    expect(report.monthCounts[6], 2);
    expect(report.busiestMonth, 1);
    expect(report.busiestMonthCount, 2);
    expect(report.isEmpty, isFalse);
  });

  test('榜单按次数排序并带上花费', () {
    final report = YearReport.build(
      year: 2026,
      items: items,
      records: records,
    );

    expect(report.ranking.map((stat) => stat.item.name), ['旅行', '理发']);
    expect(report.ranking.first.count, 3);
    expect(report.ranking.first.cost, 1500);
    expect(report.ranking.last.count, 1);
  });

  test('没有记录的年份是空报告', () {
    final report = YearReport.build(
      year: 2024,
      items: items,
      records: records,
    );

    expect(report.isEmpty, isTrue);
    expect(report.totalCount, 0);
    expect(report.activeDays, 0);
    expect(report.ranking, isEmpty);
    expect(report.busiestMonth, 0);
  });
}
