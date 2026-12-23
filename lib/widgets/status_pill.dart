import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/item_stats.dart';
import '../theme/app_colors.dart';

class RhythmStatusStyle {
  const RhythmStatusStyle({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;
}

RhythmStatusStyle rhythmStatusStyle(
  AppLocalizations l10n,
  RhythmStatus status,
) {
  switch (status) {
    case RhythmStatus.none:
      return RhythmStatusStyle(
        label: l10n.statusNone,
        foreground: AppColors.muted,
        background: const Color(0xFFF1ECE4),
      );
    case RhythmStatus.fresh:
      return RhythmStatusStyle(
        label: l10n.statusFresh,
        foreground: AppColors.inkSoft,
        background: const Color(0xFFF1ECE4),
      );
    case RhythmStatus.onTrack:
      return RhythmStatusStyle(
        label: l10n.statusOnTrack,
        foreground: AppColors.sage,
        background: AppColors.sageSoft,
      );
    case RhythmStatus.due:
      return RhythmStatusStyle(
        label: l10n.statusDue,
        foreground: AppColors.amber,
        background: AppColors.amberSoft,
      );
    case RhythmStatus.overdue:
      return RhythmStatusStyle(
        label: l10n.statusOverdue,
        foreground: AppColors.ember,
        background: AppColors.emberSoft,
      );
  }
}

Color rhythmStatusColor(RhythmStatus status) {
  switch (status) {
    case RhythmStatus.none:
    case RhythmStatus.fresh:
      return AppColors.muted;
    case RhythmStatus.onTrack:
      return AppColors.sage;
    case RhythmStatus.due:
      return AppColors.amber;
    case RhythmStatus.overdue:
      return AppColors.ember;
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final RhythmStatus status;

  @override
  Widget build(BuildContext context) {
    final style = rhythmStatusStyle(context.l10n, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: style.foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            style.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
