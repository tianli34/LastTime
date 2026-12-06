/// 分类的使用记录：用于让「自定义分类」跨页面保留，并让选过的分类上浮。
class CategoryUsage {
  const CategoryUsage({
    required this.name,
    required this.useCount,
    required this.lastUsedAt,
  });

  final String name;

  /// 被主动选中的累计次数。
  final int useCount;

  /// 最近一次选中的时间，[DateTime.millisecondsSinceEpoch]。
  final int lastUsedAt;

  CategoryUsage copyWith({int? useCount, int? lastUsedAt}) {
    return CategoryUsage(
      name: name,
      useCount: useCount ?? this.useCount,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'name': name,
      'use_count': useCount,
      'last_used_at': lastUsedAt,
    };
  }

  factory CategoryUsage.fromMap(Map<String, Object?> map) {
    return CategoryUsage(
      name: map['name'] as String,
      useCount: (map['use_count'] as num?)?.toInt() ?? 0,
      lastUsedAt: (map['last_used_at'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 排出可选分类列表：最近选过的最靠前，其次选得多的，
/// 都没选过时保持内置分类的原有顺序，自定义分类排在内置分类之后。
List<String> orderCategoryCandidates(
  Iterable<String> candidates,
  Map<String, CategoryUsage> usage, {
  List<String> fixedOrder = const <String>[],
}) {
  final unique = <String>{
    for (final name in candidates)
      if (name.trim().isNotEmpty) name.trim(),
  }.toList();

  unique.sort((a, b) {
    final aUsage = usage[a];
    final bUsage = usage[b];
    final byRecent = (bUsage?.lastUsedAt ?? 0).compareTo(
      aUsage?.lastUsedAt ?? 0,
    );
    if (byRecent != 0) return byRecent;
    final byCount = (bUsage?.useCount ?? 0).compareTo(aUsage?.useCount ?? 0);
    if (byCount != 0) return byCount;

    final aFixed = fixedOrder.indexOf(a);
    final bFixed = fixedOrder.indexOf(b);
    if (aFixed >= 0 && bFixed >= 0) return aFixed.compareTo(bFixed);
    if (aFixed >= 0) return -1;
    if (bFixed >= 0) return 1;
    return a.compareTo(b);
  });
  return unique;
}
