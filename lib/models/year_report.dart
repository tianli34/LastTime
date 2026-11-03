import '../utils/dates.dart';
import 'item.dart';
import 'item_record.dart';

class ItemYearStat {
  const ItemYearStat({
    required this.item,
    required this.count,
    required this.cost,
  });

  final Item item;
  final int count;
  final double cost;
}

class YearReport {
  const YearReport({
    required this.year,
    required this.totalCount,
    required this.activeDays,
    required this.itemCount,
    required this.totalCost,
    required this.previousYearCount,
    required this.monthCounts,
    required this.ranking,
    required this.busiestMonth,
    required this.busiestMonthCount,
  });

  final int year;
  final int totalCount;
  final int activeDays;
  final int itemCount;
  final double totalCost;
  final int previousYearCount;
  final List<int> monthCounts;
  final List<ItemYearStat> ranking;
  final int busiestMonth;
  final int busiestMonthCount;

  bool get isEmpty => totalCount == 0;

  int get changeFromPreviousYear => totalCount - previousYearCount;

  factory YearReport.build({
    required int year,
    required List<Item> items,
    required List<ItemRecord> records,
  }) {
    final monthCounts = List<int>.filled(12, 0);
    final activeDayKeys = <String>{};
    final recordsByItem = <int, List<ItemRecord>>{};
    var totalCost = 0.0;
    var totalCount = 0;
    var previousYearCount = 0;

    for (final record in records) {
      if (record.date.year == year) {
        totalCount++;
        monthCounts[record.date.month - 1]++;
        activeDayKeys.add(isoDate(record.date));
        totalCost += record.cost ?? 0;
        (recordsByItem[record.itemId] ??= <ItemRecord>[]).add(record);
      } else if (record.date.year == year - 1) {
        previousYearCount++;
      }
    }

    final itemsById = {
      for (final item in items)
        if (item.id != null) item.id!: item,
    };
    final ranking = <ItemYearStat>[];
    for (final entry in recordsByItem.entries) {
      final item = itemsById[entry.key];
      if (item == null) continue;
      final cost = entry.value.fold<double>(
        0,
        (sum, record) => sum + (record.cost ?? 0),
      );
      ranking.add(
        ItemYearStat(item: item, count: entry.value.length, cost: cost),
      );
    }
    ranking.sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      if (byCount != 0) return byCount;
      return a.item.name.compareTo(b.item.name);
    });

    var busiestMonth = 0;
    var busiestMonthCount = 0;
    for (var index = 0; index < monthCounts.length; index++) {
      if (monthCounts[index] > busiestMonthCount) {
        busiestMonth = index + 1;
        busiestMonthCount = monthCounts[index];
      }
    }

    return YearReport(
      year: year,
      totalCount: totalCount,
      activeDays: activeDayKeys.length,
      itemCount: ranking.length,
      totalCost: totalCost,
      previousYearCount: previousYearCount,
      monthCounts: monthCounts,
      ranking: ranking,
      busiestMonth: busiestMonth,
      busiestMonthCount: busiestMonthCount,
    );
  }
}
