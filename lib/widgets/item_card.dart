import 'package:flutter/material.dart';

import '../models/item.dart';
import '../models/item_stats.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';
import 'app_card.dart';
import 'emoji_tile.dart';
import 'status_pill.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.stats,
    required this.onTap,
    required this.onQuickRecord,
    this.onLongPress,
  });

  final Item item;
  final ItemStats stats;
  final VoidCallback onTap;
  final VoidCallback onQuickRecord;
  final VoidCallback? onLongPress;

  Color get _color => Color(item.colorValue);

  String get _meta {
    if (stats.count == 0) return '还没有记录过';
    if (stats.count == 1) {
      return '第一次记录 · 再记一次看节奏';
    }
    final parts = <String>[];
    if (stats.averageInterval != null) {
      parts.add('平均 ${stats.averageInterval!.round()} 天');
    }
    parts.add(stats.thisYearCount > 0 ? '今年 ${stats.thisYearCount} 次' : '共 ${stats.count} 次');
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final recordedToday = stats.daysSince == 0;
    return AppCard(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiTile(emoji: item.emoji, color: _color),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _DayBadge(stats: stats),
            ],
          ),
          if (item.showStatus &&
              stats.dueInDays != null &&
              stats.nextDate != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 12,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '预计下次 ${monthDay(stats.nextDate!)} · '
                    '${predictionHint(stats.dueInDays!)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              if (item.showStatus)
                StatusPill(status: stats.status)
              else
                const _QuietLabel(),
              const Spacer(),
              _QuickRecordButton(
                color: _color,
                recordedToday: recordedToday,
                onTap: onQuickRecord,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBadge extends StatelessWidget {
  const _DayBadge({required this.stats});

  final ItemStats stats;

  @override
  Widget build(BuildContext context) {
    final days = stats.daysSince;
    final lastDate = stats.lastDate;
    // 「距上次：今天」读着别扭，只有真的隔了天数才标这句。
    final showElapsedLabel = days != null && days > 0;
    Widget value;

    if (days == null || lastDate == null) {
      value = const Text(
        '—',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppColors.muted,
          height: 1.1,
        ),
      );
    } else if (days == 0) {
      value = const Text(
        '今天',
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          height: 1.4,
        ),
      );
    } else {
      value = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '$days',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              height: 1.05,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 2),
          const Text(
            '天',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: 86,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (showElapsedLabel) ...[
            const Text(
              '距上次',
              style: TextStyle(
                fontSize: 10.5,
                height: 1,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 4),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: value,
          ),
          const SizedBox(height: 3),
          Text(
            lastDate == null ? '还没开始' : monthDay(lastDate),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _QuickRecordButton extends StatelessWidget {
  const _QuickRecordButton({
    required this.color,
    required this.recordedToday,
    required this.onTap,
  });

  final Color color;
  final bool recordedToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = recordedToday ? AppColors.sage : color;
    final background = recordedToday
        ? AppColors.sageSoft
        : color.withValues(alpha: 0.12);
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                recordedToday ? Icons.check_rounded : Icons.add_rounded,
                size: 17,
                color: foreground,
              ),
              const SizedBox(width: 3),
              Text(
                recordedToday ? '已记录' : '记录',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuietLabel extends StatelessWidget {
  const _QuietLabel();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.do_not_disturb_on_outlined, size: 13, color: AppColors.muted),
        SizedBox(width: 5),
        Text(
          '只看记录，不设状态',
          style: TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }
}
