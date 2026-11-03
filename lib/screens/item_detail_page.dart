import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../models/item_record.dart';
import '../models/item_stats.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';
import '../widgets/app_card.dart';
import '../widgets/distribution_bars.dart';
import '../widgets/emoji_tile.dart';
import '../widgets/interval_trend_chart.dart';
import '../widgets/rhythm_bar.dart';
import '../widgets/star_rating.dart';
import '../widgets/status_pill.dart';
import 'item_edit_page.dart';
import 'record_edit_page.dart';

class ItemDetailPage extends StatefulWidget {
  const ItemDetailPage({super.key, required this.itemId});

  final int itemId;

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  bool _monthly = true;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final item = state.itemById(widget.itemId);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text(
            '这件事已经不存在了',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }

    final stats = state.statsFor(item);
    final records = state.recordsDescending(item.id!);
    final color = Color(item.colorValue);
    final today = todayOnly();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => _edit(item),
            icon: const Icon(Icons.edit_outlined),
            tooltip: '编辑事项',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: (value) {
              if (value == 'archive') _archive(item);
              if (value == 'delete') _delete(item);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'archive',
                child: Text(item.archived ? '恢复事项' : '归档事项'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('删除事项', style: TextStyle(color: AppColors.ember)),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              _DetailHeader(item: item, stats: stats),
              if (item.showStatus &&
                  stats.referenceDays != null &&
                  stats.lastDate != null) ...[
                const SizedBox(height: 22),
                RhythmBar(
                  ratio: stats.ratio ?? 0,
                  color: rhythmStatusColor(stats.status),
                  leftLabel: _referenceLabel(stats),
                  rightLabel: '已过 ${stats.daysSince} 天',
                ),
              ],
              const SizedBox(height: 20),
              _StatsCard(item: item, stats: stats, records: records),
              const SizedBox(height: 14),
              _ChartCard(
                title: '间隔变化',
                subtitle: '两次记录之间隔了多久',
                trailing: _TrendLabel(trend: stats.trend),
                child: stats.intervals.length >= 2
                    ? IntervalTrendChart(
                        points: stats.intervals,
                        color: color,
                      )
                    : _ChartPlaceholder(
                        text: stats.count >= 2
                            ? '再记录一次，就能画出间隔曲线'
                            : '记录 3 次后，这里会出现你的节奏曲线',
                      ),
              ),
              const SizedBox(height: 14),
              _ChartCard(
                title: '记录分布',
                subtitle: _monthly ? '最近 12 个月' : '按年份',
                trailing: _SegmentedToggle(
                  monthly: _monthly,
                  onChanged: (value) => setState(() => _monthly = value),
                ),
                child: stats.count == 0
                    ? const _ChartPlaceholder(text: '有记录之后，这里会显示分布')
                    : DistributionBars(
                        buckets: _monthly
                            ? _monthBuckets(records, today)
                            : _yearBuckets(records, today),
                        color: color,
                      ),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  const Text(
                    '时间轴',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${records.length} 条',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (records.isEmpty)
                AppCard(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.timeline_rounded,
                        size: 30,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        '还没有记录',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        '记录或补录第一次，时间轴会从这里开始。',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => _openRecordForm(item, backfill: true),
                        child: const Text('补录一次'),
                      ),
                    ],
                  ),
                )
              else
                for (var index = 0; index < records.length; index++)
                  _TimelineEntry(
                    record: records[index],
                    color: color,
                    isLast: index == records.length - 1,
                    onTap: () => _openRecordForm(item, record: records[index]),
                  ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.paper,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openRecordForm(item, backfill: true),
                        icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                        label: const Text('补录'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () => _recordToday(item),
                        icon: const Icon(Icons.add_rounded, size: 19),
                        label: const Text('记录今天'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _referenceLabel(ItemStats stats) {
    final expected = stats.expectedDays;
    final average = stats.averageInterval;
    if (expected != null && average != null) {
      return '期望 $expected 天 · 平均 ${average.round()} 天';
    }
    if (expected != null) return '期望间隔 $expected 天';
    return '平常间隔约 ${average!.round()} 天';
  }

  List<DistributionBucket> _monthBuckets(
    List<ItemRecord> records,
    DateTime today,
  ) {
    return List.generate(12, (index) {
      final offset = 11 - index;
      final month = DateTime(today.year, today.month - offset);
      final count = records
          .where(
            (record) =>
                record.date.year == month.year &&
                record.date.month == month.month,
          )
          .length;
      return DistributionBucket(
        label: '${month.month}',
        count: count,
        highlight: offset == 0,
      );
    });
  }

  List<DistributionBucket> _yearBuckets(
    List<ItemRecord> records,
    DateTime today,
  ) {
    if (records.isEmpty) return const [];
    final earliest = records
        .map((record) => record.date.year)
        .reduce(math.min);
    final start = math.max(earliest, today.year - 5);
    return [
      for (var year = start; year <= today.year; year++)
        DistributionBucket(
          label: '$year',
          count: records.where((record) => record.date.year == year).length,
          highlight: year == today.year,
        ),
    ];
  }

  Future<void> _edit(Item item) async {
    final result = await Navigator.of(context).push<String?>(
      MaterialPageRoute(builder: (_) => ItemEditPage(item: item)),
    );
    if (!mounted) return;
    if (result == 'deleted' || result == 'archived') {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openRecordForm(
    Item item, {
    ItemRecord? record,
    bool backfill = false,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecordEditPage(
          item: item,
          record: record,
          initialDate: backfill ? addDays(todayOnly(), -1) : null,
        ),
      ),
    );
  }

  Future<void> _recordToday(Item item) async {
    final state = context.read<AppState>();
    final stats = state.statsFor(item);
    if (stats.daysSince == 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('今天已经记录过「${item.name}」'),
            persist: false,
            action: SnackBarAction(
              label: '再记一次',
              onPressed: () => _addToday(item),
            ),
          ),
        );
      return;
    }
    await _addToday(item);
  }

  Future<void> _addToday(Item item) async {
    final state = context.read<AppState>();
    HapticFeedback.mediumImpact();
    final record = await state.quickRecord(item);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('已记录「${item.name}」· 今天'),
          persist: false,
          action: SnackBarAction(
            label: '撤销',
            onPressed: () => state.deleteRecord(
              record.id!,
              itemId: record.itemId,
            ),
          ),
        ),
      );
  }

  Future<void> _archive(Item item) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await state.setArchived(item, true);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text('已归档「${item.name}」'),
        persist: false,
        action: SnackBarAction(
          label: '撤销',
          onPressed: () => state.setArchived(item, false),
        ),
      ),
    );
  }

  Future<void> _delete(Item item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除这件事？'),
        content: Text('「${item.name}」和它的全部记录都会被删除，无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.ember),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AppState>().deleteItem(item);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.item, required this.stats});

  final Item item;
  final ItemStats stats;

  @override
  Widget build(BuildContext context) {
    final days = stats.daysSince;
    final lastDate = stats.lastDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmojiTile(
              emoji: item.emoji,
              color: Color(item.colorValue),
              size: 72,
              emojiSize: 34,
              radius: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${item.category} · ${stats.count > 0 ? '共 ${stats.count} 次记录' : '还没有记录'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '距上次',
                  style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
                const SizedBox(height: 3),
                if (days == null)
                  const Text(
                    '—',
                    style: TextStyle(
                      fontSize: 52,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: AppColors.muted,
                    ),
                  )
                else if (days == 0)
                  const Text(
                    '今天',
                    style: TextStyle(
                      fontSize: 38,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$days',
                        style: const TextStyle(
                          fontSize: 58,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          '天',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (item.showStatus)
                  StatusPill(status: stats.status)
                else
                  const Text(
                    '只看记录，不设状态',
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                const SizedBox(height: 8),
                Text(
                  lastDate == null ? '还没开始' : '上次 ${monthDay(lastDate)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
                if (item.showStatus &&
                    stats.dueInDays != null &&
                    stats.nextDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '预计 ${monthDay(stats.nextDate!)} · '
                    '${predictionHint(stats.dueInDays!)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.clayDeep,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.item,
    required this.stats,
    required this.records,
  });

  final Item item;
  final ItemStats stats;
  final List<ItemRecord> records;

  @override
  Widget build(BuildContext context) {
    final hasCost = records.any((record) => record.cost != null);
    final tiles = [
      ('总次数', stats.count > 0 ? '${stats.count} 次' : '—'),
      (
        '平均间隔',
        stats.averageInterval != null
            ? '${stats.averageInterval!.round()} 天'
            : '—'
      ),
      ('最短间隔', stats.minInterval != null ? '${stats.minInterval} 天' : '—'),
      ('最长间隔', stats.maxInterval != null ? '${stats.maxInterval} 天' : '—'),
      ('今年', '${stats.thisYearCount} 次'),
      ('总花费', hasCost ? formatMoney(stats.totalCost) : '—'),
    ];

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '数据',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              const Text(
                '来自每一次记录',
                style: TextStyle(fontSize: 10.5, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisExtent: 68,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: tiles.length,
            itemBuilder: (context, index) {
              final tile = tiles[index];
              return Container(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 9),
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tile.$1,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        tile.$2,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (stats.count < 2) ...[
            const SizedBox(height: 10),
            const Text(
              '再记录一次，就能看到平均间隔。',
              style: TextStyle(fontSize: 11.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ChartPlaceholder extends StatelessWidget {
  const _ChartPlaceholder({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.show_chart_rounded, size: 24, color: AppColors.muted),
          const SizedBox(height: 7),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendLabel extends StatelessWidget {
  const _TrendLabel({required this.trend});

  final IntervalTrend trend;

  @override
  Widget build(BuildContext context) {
    final label = switch (trend) {
      IntervalTrend.faster => '越来越频繁',
      IntervalTrend.slower => '间隔在变长',
      IntervalTrend.steady => '节奏稳定',
      IntervalTrend.unknown => null,
    };
    if (label == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

class _SegmentedToggle extends StatelessWidget {
  const _SegmentedToggle({required this.monthly, required this.onChanged});

  final bool monthly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment('按月', monthly, () => onChanged(true)),
          _segment('按年', !monthly, () => onChanged(false)),
        ],
      ),
    );
  }

  Widget _segment(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.paper : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.record,
    required this.color,
    required this.isLast,
    required this.onTap,
  });

  final ItemRecord record;
  final Color color;
  final bool isLast;
  final VoidCallback onTap;

  String get _dateLabel {
    final date = record.date;
    final sameYear = date.year == DateTime.now().year;
    final datePart = sameYear ? monthDay(date) : '${date.year}年${monthDay(date)}';
    return '$datePart · ${weekdayLabel(date)}';
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.paper, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: AppColors.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                onTap: onTap,
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _dateLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkSoft,
                          ),
                        ),
                        if (record.rating != null) ...[
                          const Spacer(),
                          StarRating(rating: record.rating!, size: 12),
                        ],
                      ],
                    ),
                    if (record.note != null) ...[
                      const SizedBox(height: 7),
                      Text(
                        record.note!,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, height: 1.55),
                      ),
                    ],
                    if (record.photoBase64 != null) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          base64Decode(record.photoBase64!),
                          width: 104,
                          height: 104,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ],
                    if (record.cost != null || record.location != null) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (record.cost != null)
                            _MetaChip(
                              icon: Icons.payments_outlined,
                              label: formatMoney(record.cost!),
                            ),
                          if (record.location != null)
                            _MetaChip(
                              icon: Icons.place_outlined,
                              label: record.location!,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: AppColors.muted),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
