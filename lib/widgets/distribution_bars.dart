import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DistributionBucket {
  const DistributionBucket({
    required this.label,
    required this.count,
    this.highlight = false,
  });

  final String label;
  final int count;
  final bool highlight;
}

class DistributionBars extends StatelessWidget {
  const DistributionBars({
    super.key,
    required this.buckets,
    required this.color,
  });

  final List<DistributionBucket> buckets;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) return const SizedBox.shrink();
    final maxCount = buckets.fold<int>(0, (max, b) => math.max(max, b.count));
    final barWidth = buckets.length > 8 ? 11.0 : 26.0;

    return SizedBox(
      height: 152,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final bucket in buckets)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    height: 14,
                    child: bucket.count > 0
                        ? Text(
                            '${bucket.count}',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSoft,
                              height: 1.2,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end: maxCount == 0 ? 0 : bucket.count / maxCount,
                    ),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      final height = bucket.count == 0
                          ? 3.0
                          : math.max(7.0, value * 96);
                      return Container(
                        width: barWidth,
                        height: height,
                        decoration: BoxDecoration(
                          color: bucket.count == 0
                              ? AppColors.line.withValues(alpha: 0.75)
                              : bucket.highlight
                                  ? color
                                  : color.withValues(alpha: 0.55),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(7),
                            bottom: Radius.circular(2),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 7),
                  Text(
                    bucket.label,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontSize: 9.5,
                      height: 1.1,
                      fontWeight:
                          bucket.highlight ? FontWeight.w700 : FontWeight.w500,
                      color: bucket.highlight
                          ? AppColors.ink
                          : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
