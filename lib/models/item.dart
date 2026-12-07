class Item {
  const Item({
    this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.category,
    this.expectedDays,
    this.showStatus = true,
    this.reminderOn = false,
    this.archived = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String emoji;
  final int colorValue;
  final String category;
  final int? expectedDays;
  final bool showStatus;
  final bool reminderOn;
  final bool archived;
  final DateTime createdAt;

  /// 空字符串表示「不设图标」，界面会退化成只显示颜色。
  bool get hasEmoji => emoji.trim().isNotEmpty;

  static const Object _unset = Object();

  Item copyWith({
    int? id,
    String? name,
    String? emoji,
    int? colorValue,
    String? category,
    Object? expectedDays = _unset,
    bool? showStatus,
    bool? reminderOn,
    bool? archived,
    DateTime? createdAt,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      category: category ?? this.category,
      expectedDays: identical(expectedDays, _unset)
          ? this.expectedDays
          : expectedDays as int?,
      showStatus: showStatus ?? this.showStatus,
      reminderOn: reminderOn ?? this.reminderOn,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'name': name,
      'emoji': emoji,
      'color': colorValue,
      'category': category,
      'expected_days': expectedDays,
      'show_status': showStatus ? 1 : 0,
      'reminder_on': reminderOn ? 1 : 0,
      'archived': archived ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Item.fromMap(Map<String, Object?> map) {
    return Item(
      id: map['id'] as int?,
      name: map['name'] as String,
      emoji: map['emoji'] as String,
      colorValue: map['color'] as int,
      category: map['category'] as String,
      expectedDays: map['expected_days'] as int?,
      showStatus: (map['show_status'] as int? ?? 1) == 1,
      reminderOn: (map['reminder_on'] as int? ?? 0) == 1,
      archived: (map['archived'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int? ?? 0,
      ),
    );
  }
}
