import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/data/presets.dart';
import 'package:last_time/models/category_usage.dart';

void main() {
  test('每个图标都有默认事项名称，且与预设事项一致', () {
    expect(emojiChoices.length, emojiDefaultNames.length);
    for (final emoji in emojiChoices) {
      final name = emojiDefaultNames[emoji];
      expect(name, isNotNull, reason: '$emoji 缺少默认事项名称');
      expect(name!.trim(), isNotEmpty, reason: '$emoji 的默认名称为空');
    }
    for (final preset in itemPresets) {
      expect(emojiChoices, contains(preset.emoji));
      expect(emojiDefaultNames[preset.emoji], preset.name);
    }
  });

  test('最近选过的自定义分类排到最前', () {
    final usage = {
      '工作': const CategoryUsage(
        name: '工作',
        useCount: 1,
        lastUsedAt: 200,
      ),
      '健康': const CategoryUsage(
        name: '健康',
        useCount: 12,
        lastUsedAt: 100,
      ),
    };
    final ordered = orderCategoryCandidates(
      [...itemCategories, '工作', '宠物'],
      usage,
      fixedOrder: itemCategories,
    );
    expect(ordered.first, '工作');
    expect(ordered[1], '健康');
    expect(ordered, contains('宠物'));
  });

  test('没选过的分类保持内置顺序，自定义分类仍在列表里', () {
    final ordered = orderCategoryCandidates(
      [...itemCategories, '工作', '工作', '  '],
      const {},
      fixedOrder: itemCategories,
    );
    expect(ordered.take(itemCategories.length).toList(), itemCategories);
    expect(ordered.last, '工作');
    expect(ordered.toSet().length, ordered.length, reason: '候选不应有重复项');
  });

  test('选得多的分类在最近使用时间相同时靠前', () {
    final ordered = orderCategoryCandidates(
      itemCategories,
      {
        '娱乐': const CategoryUsage(
          name: '娱乐',
          useCount: 5,
          lastUsedAt: 100,
        ),
        '健康': const CategoryUsage(
          name: '健康',
          useCount: 2,
          lastUsedAt: 100,
        ),
      },
      fixedOrder: itemCategories,
    );
    expect(ordered.first, '娱乐');
    expect(ordered[1], '健康');
  });
}
