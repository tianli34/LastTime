import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item_record.dart';
import '../models/year_report.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';
import '../widgets/app_card.dart';
import '../widgets/distribution_bars.dart';
import '../widgets/emoji_tile.dart';
import '../widgets/life_heatmap.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  late int _year;
  Future<Map<DateTime, int>>? _dailyCounts;
  int? _loadedYear;
  int? _loadedVersion;

  @override
  void initState() {
    super.initState();
    _year = DateTime.now().year;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final today = todayOnly();
    final report = YearReport.build(
      year: _year,
      items: state.items,
      records: state.allRecords,
    );
    final years = _availableYears(state.allRecords, today.year);

    if (_loadedYear != _year || _loadedVersion != state.dataVersion) {
      _loadedYear = _year;
      _loadedVersion = state.dataVersion;
      _dailyCounts = state.dailyCountsForYear(_year);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('年度回顾')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              _YearSelector(
                years: years,
                selected: _year,
                onChanged: (year) => setState(() => _year = year),
              ),
              const SizedBox(height: 14),
              _YearHero(report: report),
              if (report.isEmpty)
                _EmptyYear(year: _year, hasAnyRecords: state.allRecords.isNotEmpty)
              else ...[
                const SizedBox(height: 14),
                _MetricGrid(report: report),
                const SizedBox(height: 14),
                _SectionCard(
                  title: '月度节奏',
                  subtitle: report.busiestMonth > 0
                      ? '记录最多的是 ${report.busiestMonth} 月'
                      : '按月份看记录分布',
                  child: DistributionBars(
                    buckets: [
                      for (var month = 1; month <= 12; month++)
                        DistributionBucket(
                          label: '$month',
                          count: report.monthCounts[month - 1],
                          highlight: _year == today.year &&
                              today.month == month,
                        ),
                    ],
                    color: AppColors.clay,
                  ),
                ),
                const SizedBox(height: 14),
                _SectionCard(
                  title: '生活热力图',
                  subtitle: '${report.activeDays} 天有记录',
                  child: FutureBuilder<Map<DateTime, int>>(
                    future: _dailyCounts,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const SizedBox(
                          height: 130,
                          child: Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return const SizedBox(
                          height: 100,
                          child: Center(
                            child: Text(
                              '热力图加载失败',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        );
                      }
                      return LifeHeatmap(
                        year: _year,
                        counts: snapshot.data ?? const {},
                        color: AppColors.clay,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                _RankingCard(ranking: report.ranking),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<int> _availableYears(List<ItemRecord> records, int currentYear) {
    var earliest = currentYear;
    var latest = currentYear;
    for (final record in records) {
      if (record.date.year < earliest) earliest = record.date.year;
      if (record.date.year > latest) latest = record.date.year;
    }
    return [for (var year = latest; year >= earliest; year--) year];
  }
}

class _YearSelector extends StatelessWidget {
  const _YearSelector({
    required this.years,
    required this.selected,
    required this.onChanged,
  });

  final List<int> years;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: years.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final year = years[index];
          final isSelected = year == selected;
          return GestureDetector(
            onTap: () => onChanged(year),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: isSelected
                    ? null
                    : Border.all(color: AppColors.line),
              ),
              child: Text(
                '$year',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppColors.paper : AppColors.inkSoft,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _YearHero extends StatelessWidget {
  const _YearHero({required this.report});

  final YearReport report;

  String get _comparison {
    final previous = report.previousYearCount;
    if (previous == 0) return '去年还没有记录';
    final change = report.changeFromPreviousYear;
    if (change == 0) return '和去年一样多';
    if (change > 0) return '比去年多 $change 次';
    return '比去年少 ${-change} 次';
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.claySoft,
      showBorder: false,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${report.year}',
                style: const TextStyle(
                  fontSize: 44,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                  color: AppColors.clayDeep,
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text(
                  '年度回顾',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.auto_awesome_rounded,
                size: 30,
                color: AppColors.clay.withValues(alpha: 0.35),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            report.isEmpty
                ? '这一年还没有记录，留给下次开始。'
                : '这一年，你记录了 ${report.totalCount} 次，走过 ${report.activeDays} 天。',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
          if (!report.isEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _HeroTag(text: _comparison),
                if (report.busiestMonth > 0)
                  _HeroTag(text: '最常记录是 ${report.busiestMonth} 月'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.report});

  final YearReport report;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      ('记录次数', '${report.totalCount} 次', AppColors.clay),
      ('活跃天数', '${report.activeDays} 天', AppColors.sage),
      ('涉及事项', '${report.itemCount} 件', AppColors.amber),
      (
        '总花费',
        report.totalCost > 0 ? formatMoney(report.totalCost) : '—',
        AppColors.inkSoft,
      ),
    ];
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 84,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: tiles.length,
        itemBuilder: (context, index) {
          final tile = tiles[index];
          return Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: tile.$3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tile.$1,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tile.$2,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _RankingCard extends StatelessWidget {
  const _RankingCard({required this.ranking});

  final List<ItemYearStat> ranking;

  @override
  Widget build(BuildContext context) {
    final maxCount = ranking.isEmpty ? 0 : ranking.first.count;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '年度榜单',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${ranking.length} 件事',
                style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            '按记录次数排序',
            style: TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < ranking.length; index++) ...[
            _RankingRow(
              rank: index + 1,
              stat: ranking[index],
              maxCount: maxCount,
            ),
            if (index != ranking.length - 1)
              const Divider(height: 1, color: AppColors.line),
          ],
        ],
      ),
    );
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({
    required this.rank,
    required this.stat,
    required this.maxCount,
  });

  final int rank;
  final ItemYearStat stat;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final item = stat.item;
    final color = Color(item.colorValue);
    final ratio = maxCount == 0 ? 0.0 : stat.count / maxCount;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$rank',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
          ),
          EmojiTile(
            emoji: item.emoji,
            color: color,
            size: 36,
            emojiSize: 17,
            radius: 12,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${stat.count} 次',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 4,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: AppColors.line.withValues(alpha: 0.7),
                        ),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: ratio,
                          child: Container(color: color),
                        ),
                      ],
                    ),
                  ),
                ),
                if (stat.cost > 0) ...[
                  const SizedBox(height: 5),
                  Text(
                    '花费 ${formatMoney(stat.cost)}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyYear extends StatelessWidget {
  const _EmptyYear({required this.year, required this.hasAnyRecords});

  final int year;
  final bool hasAnyRecords;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 26),
        child: Column(
          children: [
            const Icon(
              Icons.insights_rounded,
              size: 30,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              '$year 年还没有记录',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasAnyRecords
                  ? '切换到其他年份，或回到首页记录一次。'
                  : '记录几次之后，这里会长出你的年度报告和热力图。',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.6,
                color: AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
