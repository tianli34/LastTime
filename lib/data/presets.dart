import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/item.dart';
import '../theme/app_colors.dart';

/// 导入时没写分类的事项归到这里。
const String fallbackCategory = '其他';

/// 内置分类。这些中文名同时是写进数据库和备份的存储值，不随界面语言变化，
/// 所以切换语言、升级和换机都不需要迁移数据；展示时一律经过 [categoryLabel]。
const List<String> itemCategories = [
  '个人护理',
  '健康',
  '娱乐',
  '社交',
  '家务',
  '购物',
  fallbackCategory,
];

/// 分类的展示名称：内置分类按界面语言翻译，自定义分类原样显示。
String categoryLabel(AppLocalizations l10n, String category) {
  return switch (category) {
    '个人护理' => l10n.categoryPersonalCare,
    '健康' => l10n.categoryHealth,
    '娱乐' => l10n.categoryEntertainment,
    '社交' => l10n.categorySocial,
    '家务' => l10n.categoryHousework,
    '购物' => l10n.categoryShopping,
    fallbackCategory => l10n.categoryOther,
    _ => category,
  };
}

/// [categoryLabel] 的逆操作：任何一种语言写的内置分类都还原成存储值，
/// 其余的当作自定义分类原样返回。
String categoryFromLabel(String label) {
  final text = label.trim();
  final lower = text.toLowerCase();
  for (final category in itemCategories) {
    for (final l10n in allLocalizations) {
      if (categoryLabel(l10n, category).toLowerCase() == lower) return category;
    }
  }
  return text;
}

class ItemPreset {
  const ItemPreset({
    required this.emoji,
    required this.category,
    required this.expectedDays,
    required this.color,
  });

  final String emoji;
  final String category;
  final int expectedDays;
  final Color color;

  /// 事项名称，与图标的默认名称一致。
  String nameIn(AppLocalizations l10n) => emojiDefaultName(l10n, emoji)!;

  Item toItem(AppLocalizations l10n) {
    return Item(
      name: nameIn(l10n),
      emoji: emoji,
      colorValue: color.toARGB32(),
      category: category,
      expectedDays: expectedDays,
      createdAt: DateTime.now(),
    );
  }
}

const List<ItemPreset> itemPresets = [
  ItemPreset(
    emoji: '💇',
    category: '个人护理',
    expectedDays: 30,
    color: AppColors.clay,
  ),
  ItemPreset(
    emoji: '🦷',
    category: '个人护理',
    expectedDays: 180,
    color: Color(0xFF6C8CA6),
  ),
  ItemPreset(
    emoji: '🩺',
    category: '健康',
    expectedDays: 365,
    color: AppColors.sage,
  ),
  ItemPreset(
    emoji: '🩸',
    category: '健康',
    expectedDays: 180,
    color: Color(0xFFB57580),
  ),
  ItemPreset(
    emoji: '✈️',
    category: '娱乐',
    expectedDays: 180,
    color: Color(0xFF5C8D88),
  ),
  ItemPreset(
    emoji: '🎬',
    category: '娱乐',
    expectedDays: 45,
    color: Color(0xFF8E7AA8),
  ),
  ItemPreset(
    emoji: '🍜',
    category: '娱乐',
    expectedDays: 30,
    color: AppColors.amber,
  ),
  ItemPreset(
    emoji: '🛏️',
    category: '家务',
    expectedDays: 14,
    color: Color(0xFFA57B52),
  ),
  ItemPreset(
    emoji: '🧹',
    category: '家务',
    expectedDays: 90,
    color: AppColors.sage,
  ),
  ItemPreset(
    emoji: '☎️',
    category: '社交',
    expectedDays: 7,
    color: Color(0xFFB57580),
  ),
  ItemPreset(
    emoji: '🍻',
    category: '社交',
    expectedDays: 60,
    color: AppColors.amber,
  ),
  ItemPreset(
    emoji: '👕',
    category: '购物',
    expectedDays: 90,
    color: Color(0xFF8E7AA8),
  ),
];

/// 图标面板的可选项，顺序即展示顺序，每个都要在 [emojiDefaultName] 里有名称。
const List<String> emojiChoices = [
  '💇',
  '🦷',
  '✈️',
  '🎬',
  '🍜',
  '🛏️',
  '🧹',
  '☎️',
  '🍻',
  '👕',
  '🩺',
  '🩸',
  '🏃',
  '📚',
  '🎮',
  '🎵',
  '🐶',
  '🐱',
  '🌱',
  '☕',
  '🍰',
  '🛒',
  '🧺',
  '🚿',
  '💊',
  '🏊',
  '⛰️',
  '🎨',
  '🎂',
  '📦',
  '🧳',
  '🚗',
  '🎧',
  '📷',
  '🪥',
  '🧴',
  '💅',
  '🌙',
  '🏠',
  '⭐️',
];

/// 每个内置图标对应的一件默认事项名称，自定义图标没有默认名称，返回 null。
/// 事项名称输入框为空、或里面仍是上一个图标自动带入的名字（用户没手改过）时，
/// 点选图标会自动换成这里的名字；用户自己写过的名字不会被覆盖。
String? emojiDefaultName(AppLocalizations l10n, String emoji) {
  return switch (emoji) {
    '💇' => l10n.emojiNameHaircut,
    '🦷' => l10n.emojiNameTeethCleaning,
    '✈️' => l10n.emojiNameTravel,
    '🎬' => l10n.emojiNameMovie,
    '🍜' => l10n.emojiNameBigMeal,
    '🛏️' => l10n.emojiNameChangeSheets,
    '🧹' => l10n.emojiNameDeepClean,
    '☎️' => l10n.emojiNameCallParents,
    '🍻' => l10n.emojiNameFriends,
    '👕' => l10n.emojiNameBuyClothes,
    '🩺' => l10n.emojiNameCheckup,
    '🩸' => l10n.emojiNameDonateBlood,
    '🏃' => l10n.emojiNameRun,
    '📚' => l10n.emojiNameRead,
    '🎮' => l10n.emojiNamePlayGames,
    '🎵' => l10n.emojiNameMusic,
    '🐶' => l10n.emojiNameWalkDog,
    '🐱' => l10n.emojiNameFeedCat,
    '🌱' => l10n.emojiNameWaterPlants,
    '☕' => l10n.emojiNameCoffee,
    '🍰' => l10n.emojiNameDessert,
    '🛒' => l10n.emojiNameGroceries,
    '🧺' => l10n.emojiNameLaundry,
    '🚿' => l10n.emojiNameShower,
    '💊' => l10n.emojiNameMedicine,
    '🏊' => l10n.emojiNameSwim,
    '⛰️' => l10n.emojiNameHike,
    '🎨' => l10n.emojiNamePaint,
    '🎂' => l10n.emojiNameBirthday,
    '📦' => l10n.emojiNamePackage,
    '🧳' => l10n.emojiNamePack,
    '🚗' => l10n.emojiNameWashCar,
    '🎧' => l10n.emojiNamePodcast,
    '📷' => l10n.emojiNamePhotos,
    '🪥' => l10n.emojiNameToothbrush,
    '🧴' => l10n.emojiNameSkincare,
    '💅' => l10n.emojiNameManicure,
    '🌙' => l10n.emojiNameSleepEarly,
    '🏠' => l10n.emojiNameTidyRoom,
    '⭐️' => l10n.emojiNameAnniversary,
    _ => null,
  };
}

/// 「添加自定义图标」弹窗里的快捷候选，全部避开 [emojiChoices] 中已有的图标。
const List<String> customEmojiSuggestions = [
  '🎹',
  '🧋',
  '🪴',
  '🧘',
  '🚴',
  '🏸',
  '🍳',
  '🧶',
  '🎸',
  '🛠️',
  '🐟',
  '🧾',
  '💻',
  '🧼',
  '🩹',
  '🛌',
];
