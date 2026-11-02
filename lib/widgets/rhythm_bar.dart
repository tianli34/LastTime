import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class RhythmBar extends StatelessWidget {
  const RhythmBar({
    super.key,
    required this.ratio,
    required this.color,
    required this.leftLabel,
    required this.rightLabel,
  });

  final double ratio;
  final Color color;
  final String leftLabel;
  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    final fill = ratio.clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          children: [
            Text(
              leftLabel,
              style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
            ),
            const Spacer(),
            Text(
              rightLabel,
              style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: AppColors.line.withValues(alpha: 0.9)),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fill == 0 ? 0.02 : fill,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
