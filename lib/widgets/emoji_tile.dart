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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        emoji,
        style: TextStyle(fontSize: emojiSize, height: 1.1),
        textAlign: TextAlign.center,
      ),
    );
  }
}
