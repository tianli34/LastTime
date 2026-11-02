import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/models/item_record.dart';
import 'package:last_time/models/item_stats.dart';

ItemRecord _record(
  DateTime date, {
  int itemId = 1,
  double? cost,
  int? rating,
}) {
  return ItemRecord(
    itemId: itemId,
    date: date,
    cost: cost,
    rating: rating,
    createdAt: date,
  );
}

void main() {
  final today = DateTime(2026, 11, 1);

  test('没有记录时是空白状态', () {
    final stats = ItemStats.fromRecords(const [], today: today);
    expect(stats.count, 0);
    expect(stats.status, RhythmStatus.none);
    expect(stats.averageInterval, isNull);
    expect(stats.daysSince, isNull);
    expect(stats.nextDate, isNull);
  });

  test('只有一次记录时显示刚起步', () {
    final stats = ItemStats.fromRecords(
      [_record(DateTime(2026, 10, 9))],
      today: today,
    );
    expect(stats.count, 1);
    expect(stats.daysSince, 23);
    expect(stats.averageInterval, isNull);
    expect(stats.status, RhythmStatus.fresh);
    expect(stats.nextDate, isNull);
  });

  test('多次记录的间隔、极值、花费与预测', () {
    final stats = ItemStats.fromRecords(
      [
        _record(DateTime(2026, 9, 1), cost: 30),
        _record(DateTime(2026, 9, 21), cost: 50),
        _record(DateTime(2026, 10, 11)),
        _record(DateTime(2026, 10, 26), cost: 20, rating: 4),
      ],
      today: today,
    );

    expect(stats.count, 4);
    expect(stats.lastDate, DateTime(2026, 10, 26));
    expect(stats.daysSince, 6);
    expect(stats.intervals.map((point) => point.days), [20, 20, 15]);
    expect(stats.minInterval, 15);
    expect(stats.maxInterval, 20);
    expect(stats.averageInterval, closeTo(55 / 3, 0.001));
    expect(stats.status, RhythmStatus.onTrack);
    expect(stats.thisYearCount, 4);
    expect(stats.totalCost, 100);
    expect(stats.nextDate, DateTime(2026, 11, 13));
  });

  test('同一天的重复记录不参与间隔计算', () {
    final stats = ItemStats.fromRecords(
      [
        _record(DateTime(2026, 10, 31, 9)),
        _record(DateTime(2026, 10, 31, 20)),
      ],
      today: today,
    );
    expect(stats.count, 2);
    expect(stats.intervals, isEmpty);
    expect(stats.averageInterval, isNull);
    expect(stats.status, RhythmStatus.fresh);
    expect(stats.daysSince, 1);
  });

  test('期望间隔优先于历史平均间隔', () {
    final stats = ItemStats.fromRecords(
      [_record(DateTime(2026, 10, 1))],
      today: today,
      expectedDays: 15,
    );
    expect(stats.daysSince, 31);
    expect(stats.referenceDays, 15);
    expect(stats.status, RhythmStatus.overdue);
    expect(stats.nextDate, DateTime(2026, 10, 16));
  });

  test('状态阈值：0.8 与 1.2', () {
    RhythmStatus statusFor(int sinceDays) {
      final last = today.subtract(Duration(days: sinceDays));
      final earlier = last.subtract(const Duration(days: 10));
      return ItemStats.fromRecords(
        [_record(earlier), _record(last)],
        today: today,
      ).status;
    }

    expect(statusFor(7), RhythmStatus.onTrack);
    expect(statusFor(8), RhythmStatus.due);
    expect(statusFor(11), RhythmStatus.due);
    expect(statusFor(12), RhythmStatus.overdue);
  });

  test('间隔趋势判断', () {
    IntervalTrend trendFor(List<int> gaps) {
      final start = DateTime(2026, 1, 1);
      final dates = <DateTime>[start];
      for (final gap in gaps) {
        dates.add(dates.last.add(Duration(days: gap)));
      }
      return ItemStats.fromRecords(
        dates.map(_record).toList(),
        today: today,
      ).trend;
    }

    expect(trendFor([30, 28]), IntervalTrend.unknown);
    expect(trendFor([30, 28, 12, 10]), IntervalTrend.faster);
    expect(trendFor([10, 12, 28, 30]), IntervalTrend.slower);
    expect(trendFor([20, 21, 19, 20]), IntervalTrend.steady);
  });
}
