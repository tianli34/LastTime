import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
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

  String _meta(AppLocalizations l10n) {
    if (stats.count == 0) return l10n.cardNoRecords;
    if (stats.count == 1) return l10n.cardFirstRecord;
    final parts = <String>[];
    if (stats.averageInterval != null) {
      parts.add(l10n.cardAverage(stats.averageInterval!.round()));
    }
    parts.add(
      stats.thisYearCount > 0
          ? l10n.cardThisYear(stats.thisYearCount)
          : l10n.cardTotal(stats.count),
    );
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                        _meta(l10n),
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
                    l10n.nextExpected(
                      stats.nextDate!,
                      predictionHint(l10n, stats.dueInDays!),
                    ),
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
    final l10n = context.l10n;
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
      value = Text(
        l10n.today,
        style: const TextStyle(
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
          Text(
            l10n.daysUnit(days),
            style: const TextStyle(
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
            // 英文等写法较长，固定宽度里整体缩小而不是溢出。
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                l10n.sinceLastTime,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1,
                  color: AppColors.muted,
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
          // 单位较长的语言配上四位数会超出固定宽度，整体缩小而不是溢出。
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedSwitcher(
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
          ),
          const SizedBox(height: 3),
          Text(
            lastDate == null ? l10n.notStarted : l10n.shortDate(lastDate),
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
                recordedToday ? context.l10n.recorded : context.l10n.record,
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.do_not_disturb_on_outlined,
          size: 13,
          color: AppColors.muted,
        ),
        const SizedBox(width: 5),
        Text(
          context.l10n.statusHidden,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }
}
