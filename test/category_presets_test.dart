import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/data/presets.dart';
import 'package:last_time/l10n/l10n.dart';
import 'package:last_time/models/category_usage.dart';

void main() {
  test('每个图标在每种语言里都有默认事项名称，预设事项的图标都在列表里', () {
    expect(emojiChoices.toSet().length, emojiChoices.length);
    for (final l10n in allLocalizations) {
      for (final emoji in emojiChoices) {
        final name = emojiDefaultName(l10n, emoji);
        final reason = '$emoji 在 ${l10n.localeName} 里缺少默认事项名称';
        expect(name, isNotNull, reason: reason);
        expect(name!.trim(), isNotEmpty, reason: reason);
      }
    }
    for (final preset in itemPresets) {
      expect(emojiChoices, contains(preset.emoji));
      expect(itemCategories, contains(preset.category));
    }
  });

  test('内置分类按语言显示，任何语言的写法都能还原成存储值', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final zh = lookupAppLocalizations(const Locale('zh'));
    expect(categoryLabel(en, '健康'), 'Health');
    expect(categoryLabel(zh, '健康'), '健康');
    expect(categoryLabel(en, '毛孩子'), '毛孩子');
    for (final l10n in allLocalizations) {
      for (final category in itemCategories) {
        expect(categoryFromLabel(categoryLabel(l10n, category)), category);
      }
    }
    expect(categoryFromLabel(' health '), '健康');
    expect(categoryFromLabel(' 毛孩子 '), '毛孩子');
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
