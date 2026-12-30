import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';

class LifeHeatmap extends StatelessWidget {
  const LifeHeatmap({
    super.key,
    required this.year,
    required this.counts,
    required this.color,
  });

  final int year;
  final Map<DateTime, int> counts;
  final Color color;

  static const _minCell = 6.0;
  static const _maxCell = 11.0;
  static const _gap = 2.0;
  static const _rowGap = 3.0;
  static const _monthLabelHeight = 16.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final firstDay = DateTime(year, 1, 1);
    final lastDay = DateTime(year, 12, 31);
    final gridStart = addDays(firstDay, -(firstDay.weekday - 1));
    final totalDays = daysBetween(gridStart, lastDay) + 1;
    final weeks = (totalDays / 7).ceil();
    final monthLabels = _monthLabels(gridStart, weeks);

    return LayoutBuilder(
      builder: (context, constraints) {
        const labelColumnWidth = 20.0;
        final available =
            (constraints.maxWidth - labelColumnWidth).clamp(0.0, double.infinity);
        final fitCell =
            (available - (weeks - 1) * _gap) / weeks;
        final cell = fitCell.clamp(_minCell, _maxCell).toDouble();
        final gridHeight = 7 * cell + 6 * _rowGap;
        final gridWidth = weeks * cell + (weeks - 1) * _gap;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: gridHeight + _monthLabelHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 16,
                    child: Column(
                      children: [
                        const SizedBox(height: _monthLabelHeight),
                        for (var index = 0; index < 7; index++)
                          SizedBox(
                            width: 16,
                            height: cell + (index == 6 ? 0 : _rowGap),
                            // 隔行标注，不然太挤。
                            child: index.isOdd
                                ? null
                                : Text(
                                    l10n.weekdayNarrow(
                                      addDays(gridStart, index),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      height: 1,
                                      color: AppColors.muted,
                                    ),
                                  ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: gridWidth,
                        height: gridHeight + _monthLabelHeight,
                        child: Stack(
                          children: [
                            for (final entry in monthLabels.entries)
                              Positioned(
                                left: entry.key * (cell + _gap),
                                top: 0,
                                child: Text(
                                  l10n.monthShort(DateTime(year, entry.value)),
                                  style: const TextStyle(
                                    fontSize: 8.5,
                                    height: 1.2,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                            for (var week = 0; week < weeks; week++)
                              Positioned(
                                left: week * (cell + _gap),
                                top: _monthLabelHeight,
                                child: Column(
                                  spacing: _rowGap,
                                  children: [
                                    for (var weekday = 0; weekday < 7; weekday++)
                                      _buildCell(
                                        addDays(
                                          gridStart,
                                          week * 7 + weekday,
                                        ),
                                        cell,
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  l10n.heatmapLess,
                  style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                ),
                const SizedBox(width: 6),
                for (final level in const [0.0, 0.25, 0.45, 0.7, 1.0])
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      color: level == 0
                          ? AppColors.line.withValues(alpha: 0.6)
                          : color.withValues(alpha: level),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                const SizedBox(width: 3),
                Text(
                  l10n.heatmapMore,
                  style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCell(DateTime date, double cell) {
    if (date.year != year) {
      return SizedBox(width: cell, height: cell);
    }
    final count = counts[dateOnly(date)] ?? 0;
    final alpha = switch (count) {
      <= 0 => 0.0,
      1 => 0.28,
      <= 3 => 0.5,
      <= 5 => 0.72,
      _ => 1.0,
    };
    return Container(
      width: cell,
      height: cell,
      decoration: BoxDecoration(
        color: count == 0
            ? AppColors.line.withValues(alpha: 0.55)
            : color.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(2.5),
      ),
    );
  }

  Map<int, int> _monthLabels(DateTime gridStart, int weeks) {
    final labels = <int, int>{};
    int? previousMonth;
    for (var week = 0; week < weeks; week++) {
      int? month;
      for (var day = 0; day < 7; day++) {
        final date = addDays(gridStart, week * 7 + day);
        if (date.year == year) {
          month = date.month;
          break;
        }
      }
      if (month != null && month != previousMonth) {
        labels[week] = month;
        previousMonth = month;
      }
    }
    return labels;
  }
}
