/// 自定义图标的使用记录：让添加过的 emoji 跨页面、跨启动保留。
class EmojiUsage {
  const EmojiUsage({
    required this.emoji,
    required this.useCount,
    required this.lastUsedAt,
  });

  final String emoji;

  /// 被主动选中 / 添加的累计次数。
  final int useCount;

  /// 最近一次使用的时间，[DateTime.millisecondsSinceEpoch]。
  final int lastUsedAt;

  EmojiUsage copyWith({int? useCount, int? lastUsedAt}) {
    return EmojiUsage(
      emoji: emoji,
      useCount: useCount ?? this.useCount,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'emoji': emoji,
      'use_count': useCount,
      'last_used_at': lastUsedAt,
    };
  }

  factory EmojiUsage.fromMap(Map<String, Object?> map) {
    return EmojiUsage(
      emoji: map['emoji'] as String,
      useCount: (map['use_count'] as num?)?.toInt() ?? 0,
      lastUsedAt: (map['last_used_at'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 自定义图标按「最近用过 → 用得最多」排列，内置图标的顺序由调用方保持不变。
List<String> orderCustomEmojis(Iterable<EmojiUsage> usage) {
  final entries = usage.where((entry) => entry.emoji.trim().isNotEmpty).toList();
  entries.sort((a, b) {
    final byRecent = b.lastUsedAt.compareTo(a.lastUsedAt);
    if (byRecent != 0) return byRecent;
    final byCount = b.useCount.compareTo(a.useCount);
    if (byCount != 0) return byCount;
    return a.emoji.compareTo(b.emoji);
  });
  return [for (final entry in entries) entry.emoji];
}
