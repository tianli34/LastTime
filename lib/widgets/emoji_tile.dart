import 'package:flutter/material.dart';

class EmojiTile extends StatelessWidget {
  const EmojiTile({
    super.key,
    required this.emoji,
    required this.color,
    this.size = 54,
    this.emojiSize = 27,
    this.radius = 18,
  });

  final String emoji;
  final Color color;
  final double size;
  final double emojiSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final text = emoji.trim();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: text.isEmpty
            ? color.withValues(alpha: 0.08)
            : color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(radius),
        // 不设图标时用一圈浅边，让它看起来是「留白」而不是漏画了图标。
        border: text.isEmpty
            ? Border.all(color: color.withValues(alpha: 0.28), width: 1.2)
            : null,
      ),
      alignment: Alignment.center,
      child: text.isEmpty
          ? Container(
              width: size * 0.2,
              height: size * 0.2,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
            )
          : Text(
              text,
              style: TextStyle(fontSize: emojiSize, height: 1.1),
              textAlign: TextAlign.center,
            ),
    );
  }
}
