import '../utils/dates.dart';
import 'item_record.dart';

enum RhythmStatus { none, fresh, onTrack, due, overdue }

enum IntervalTrend { unknown, steady, faster, slower }

class IntervalPoint {
  const IntervalPoint({required this.endDate, required this.days});

  final DateTime endDate;
  final int days;
}

class ItemStats {
  const ItemStats({
    required this.count,
    required this.lastDate,
    required this.daysSince,
    required this.intervals,
    required this.averageInterval,
    required this.minInterval,
    required this.maxInterval,
    required this.thisYearCount,
    required this.totalCost,
    required this.expectedDays,
    required this.referenceDays,
    required this.ratio,
    required this.status,
    required this.nextDate,
    required this.trend,
  });

  final int count;
  final DateTime? lastDate;
  final int? daysSince;
  final List<IntervalPoint> intervals;
  final double? averageInterval;
  final int? minInterval;
  final int? maxInterval;
  final int thisYearCount;
  final double totalCost;
  final int? expectedDays;
  final double? referenceDays;
  final double? ratio;
  final RhythmStatus status;
  final DateTime? nextDate;
  final IntervalTrend trend;

  int? get dueInDays {
    final reference = referenceDays;
    final since = daysSince;
    if (reference == null || since == null) return null;
    return reference.round() - since;
  }

  factory ItemStats.fromRecords(
    List<ItemRecord> records, {
    required DateTime today,
    int? expectedDays,
  }) {
    if (records.isEmpty) {
      return ItemStats(
        count: 0,
        lastDate: null,
        daysSince: null,
        intervals: const [],
        averageInterval: null,
        minInterval: null,
        maxInterval: null,
        thisYearCount: 0,
        totalCost: 0,
        expectedDays: expectedDays,
        referenceDays: expectedDays?.toDouble(),
        ratio: null,
        status: RhythmStatus.none,
        nextDate: null,
        trend: IntervalTrend.unknown,
      );
    }

    final sorted = [...records]..sort((a, b) => a.date.compareTo(b.date));
    final lastDate = dateOnly(sorted.last.date);
    final since = daysBetween(lastDate, today).clamp(0, 1 << 31);

    final uniqueDates = <DateTime>[];
    for (final record in sorted) {
      final day = dateOnly(record.date);
      if (uniqueDates.isEmpty || !isSameDay(uniqueDates.last, day)) {
        uniqueDates.add(day);
      }
    }

    final intervals = <IntervalPoint>[];
    for (var i = 1; i < uniqueDates.length; i++) {
      intervals.add(
        IntervalPoint(
          endDate: uniqueDates[i],
          days: daysBetween(uniqueDates[i - 1], uniqueDates[i]),
        ),
      );
    }

    double? average;
    int? minInterval;
    int? maxInterval;
    if (intervals.isNotEmpty) {
      final total = intervals.fold<int>(0, (sum, item) => sum + item.days);
      average = total / intervals.length;
      minInterval = intervals.map((e) => e.days).reduce((a, b) => a < b ? a : b);
      maxInterval = intervals.map((e) => e.days).reduce((a, b) => a > b ? a : b);
    }

    final reference = expectedDays?.toDouble() ?? average;
    final ratio = (reference != null && reference > 0) ? since / reference : null;

    RhythmStatus status;
    if (ratio == null) {
      status = RhythmStatus.fresh;
    } else if (ratio < 0.8) {
      status = RhythmStatus.onTrack;
    } else if (ratio < 1.2) {
      status = RhythmStatus.due;
    } else {
      status = RhythmStatus.overdue;
    }

    final totalCost = sorted.fold<double>(0, (sum, item) => sum + (item.cost ?? 0));
    final thisYearCount =
        sorted.where((record) => record.date.year == today.year).length;

    IntervalTrend trend = IntervalTrend.unknown;
    if (intervals.length >= 4) {
      final middle = intervals.length ~/ 2;
      final earlier = intervals
              .sublist(0, middle)
              .fold<int>(0, (sum, item) => sum + item.days) /
          middle;
      final recent = intervals
              .sublist(middle)
              .fold<int>(0, (sum, item) => sum + item.days) /
          (intervals.length - middle);
      if (recent < earlier * 0.85) {
        trend = IntervalTrend.faster;
      } else if (recent > earlier * 1.15) {
        trend = IntervalTrend.slower;
      } else {
        trend = IntervalTrend.steady;
      }
    }

    return ItemStats(
      count: sorted.length,
      lastDate: lastDate,
      daysSince: since,
      intervals: intervals,
      averageInterval: average,
      minInterval: minInterval,
      maxInterval: maxInterval,
      thisYearCount: thisYearCount,
      totalCost: totalCost,
      expectedDays: expectedDays,
      referenceDays: reference,
      ratio: ratio,
      status: status,
      nextDate: reference == null
          ? null
          : addDays(lastDate, reference.round()),
      trend: trend,
    );
  }
}
