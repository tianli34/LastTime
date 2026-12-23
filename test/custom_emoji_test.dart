import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/data/presets.dart';
import 'package:last_time/l10n/l10n.dart';
import 'package:last_time/models/emoji_usage.dart';
import 'package:last_time/utils/emoji_input.dart';

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));

  group('nameForEmojiSelection', () {
    test('名称还空着时，首次选图标带入默认名称', () {
      expect(
        nameForEmojiSelection(
          zh,
          emoji: '💇',
          currentName: '',
          autoFilledName: null,
        ),
        '理发',
      );
      expect(
        nameForEmojiSelection(
          zh,
          emoji: '🦷',
          currentName: '   ',
          autoFilledName: null,
        ),
        '洗牙',
      );
    });

    test('名称还是上一个图标带入的原样内容时，切换图标也跟着换', () {
      expect(
        nameForEmojiSelection(
          zh,
          emoji: '🦷',
          currentName: '理发',
          autoFilledName: '理发',
        ),
        '洗牙',
      );
    });

    test('用户自己写过的名字不会被图标覆盖', () {
      expect(
        nameForEmojiSelection(
          zh,
          emoji: '🦷',
          currentName: '陪妈妈看牙',
          autoFilledName: null,
        ),
        isNull,
      );
      expect(
        nameForEmojiSelection(
          zh,
          emoji: '🦷',
          currentName: '陪妈妈看牙',
          autoFilledName: '理发',
        ),
        isNull,
      );
    });

    test('换成没有默认名称的自定义图标时，撤掉自动带入的名字', () {
      expect(
        nameForEmojiSelection(
          zh,
          emoji: '🎹',
          currentName: '理发',
          autoFilledName: '理发',
        ),
        '',
      );
    });
  });

  group('normalizeCustomEmoji', () {
    test('接受常见单个 emoji 及带变体选择符的写法', () {
      for (final emoji in ['🎹', '🧋', '✈️', '☎️', '⭐️', '❤️', '🛠️']) {
        expect(normalizeCustomEmoji(emoji), emoji, reason: '$emoji 应通过');
      }
      expect(normalizeCustomEmoji('  🎹  '), '🎹');
    });

    test('接受组合 emoji：肤色、ZWJ、旗帜、keycap', () {
      for (final emoji in ['👍🏽', '👨‍👩‍👧', '🇨🇳', '1️⃣']) {
        expect(normalizeCustomEmoji(emoji), emoji, reason: '$emoji 应通过');
      }
    });

    test('拒绝空内容、普通文字和多个不相干的图标', () {
      for (final raw in [
        '',
        '   ',
        '理发',
        'A',
        '🎹 钢琴',
        'ab',
        '🍎🍌',
        '🎹🎹',
        '!',
      ]) {
        expect(normalizeCustomEmoji(raw), isNull, reason: '$raw 不应通过');
      }
    });
  });

  test('快捷候选都是内置图标之外且合法的 emoji', () {
    for (final emoji in customEmojiSuggestions) {
      expect(emojiChoices, isNot(contains(emoji)), reason: '$emoji 已在内置列表');
      expect(normalizeCustomEmoji(emoji), emoji);
    }
    expect(
      customEmojiSuggestions.toSet().length,
      customEmojiSuggestions.length,
      reason: '快捷候选不应有重复项',
    );
  });

  test('自定义图标按最近使用、次数排序，忽略空白项', () {
    final ordered = orderCustomEmojis([
      const EmojiUsage(emoji: '🎹', useCount: 9, lastUsedAt: 100),
      const EmojiUsage(emoji: '🧋', useCount: 1, lastUsedAt: 300),
      const EmojiUsage(emoji: '🪴', useCount: 1, lastUsedAt: 200),
      const EmojiUsage(emoji: '🧘', useCount: 5, lastUsedAt: 200),
      const EmojiUsage(emoji: ' ', useCount: 99, lastUsedAt: 999),
    ]);
    expect(ordered, ['🧋', '🧘', '🪴', '🎹']);
  });

  test('EmojiUsage 与数据库 map 可互相转换', () {
    const usage = EmojiUsage(emoji: '🎹', useCount: 3, lastUsedAt: 123);
    final restored = EmojiUsage.fromMap(usage.toMap());
    expect(restored.emoji, '🎹');
    expect(restored.useCount, 3);
    expect(restored.lastUsedAt, 123);
    expect(usage.copyWith(useCount: 4).useCount, 4);
    expect(EmojiUsage.fromMap(const {'emoji': '🧋'}).useCount, 0);
  });

  test('候选面板去掉已移除的图标，内置在前、自定义在后且不重复', () {
    expect(
      visibleEmojiCandidates(
        builtIn: const ['💇', '🦷', '✈️'],
        custom: const ['🎹', '💇', '🧋'],
        hidden: const {'🦷'},
      ),
      ['💇', '✈️', '🎹', '🧋'],
    );
    expect(
      visibleEmojiCandidates(
        builtIn: const ['💇'],
        custom: const [],
        hidden: const {'💇'},
      ),
      isEmpty,
    );
    expect(
      visibleEmojiCandidates(
        builtIn: const ['💇', ' '],
        custom: const [''],
        hidden: const {},
      ),
      ['💇'],
    );
  });
}
