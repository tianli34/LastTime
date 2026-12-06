import 'package:flutter/material.dart';

import '../models/item.dart';
import '../theme/app_colors.dart';

const List<String> itemCategories = [
  '个人护理',
  '健康',
  '娱乐',
  '社交',
  '家务',
  '购物',
  '其他',
];

class ItemPreset {
  const ItemPreset({
    required this.name,
    required this.emoji,
    required this.category,
    required this.expectedDays,
    required this.color,
  });

  final String name;
  final String emoji;
  final String category;
  final int expectedDays;
  final Color color;

  Item toItem() {
    return Item(
      name: name,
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
    name: '理发',
    emoji: '💇',
    category: '个人护理',
    expectedDays: 30,
    color: AppColors.clay,
  ),
  ItemPreset(
    name: '洗牙',
    emoji: '🦷',
    category: '个人护理',
    expectedDays: 180,
    color: Color(0xFF6C8CA6),
  ),
  ItemPreset(
    name: '体检',
    emoji: '🩺',
    category: '健康',
    expectedDays: 365,
    color: AppColors.sage,
  ),
  ItemPreset(
    name: '献血',
    emoji: '🩸',
    category: '健康',
    expectedDays: 180,
    color: Color(0xFFB57580),
  ),
  ItemPreset(
    name: '旅行',
    emoji: '✈️',
    category: '娱乐',
    expectedDays: 180,
    color: Color(0xFF5C8D88),
  ),
  ItemPreset(
    name: '看电影',
    emoji: '🎬',
    category: '娱乐',
    expectedDays: 45,
    color: Color(0xFF8E7AA8),
  ),
  ItemPreset(
    name: '吃大餐',
    emoji: '🍜',
    category: '娱乐',
    expectedDays: 30,
    color: AppColors.amber,
  ),
  ItemPreset(
    name: '换床单',
    emoji: '🛏️',
    category: '家务',
    expectedDays: 14,
    color: Color(0xFFA57B52),
  ),
  ItemPreset(
    name: '大扫除',
    emoji: '🧹',
    category: '家务',
    expectedDays: 90,
    color: AppColors.sage,
  ),
  ItemPreset(
    name: '给父母打电话',
    emoji: '☎️',
    category: '社交',
    expectedDays: 7,
    color: Color(0xFFB57580),
  ),
  ItemPreset(
    name: '朋友聚会',
    emoji: '🍻',
    category: '社交',
    expectedDays: 60,
    color: AppColors.amber,
  ),
  ItemPreset(
    name: '买衣服',
    emoji: '👕',
    category: '购物',
    expectedDays: 90,
    color: Color(0xFF8E7AA8),
  ),
];

/// 每个可选图标对应的一件默认事项名称。
/// 事项名称输入框为空、或里面仍是上一个图标自动带入的名字（用户没手改过）时，
/// 点选图标会自动换成这里的名字；用户自己写过的名字不会被覆盖。
/// 前 12 项与 [itemPresets] 保持一致。Map 的顺序即图标面板的展示顺序。
const Map<String, String> emojiDefaultNames = {
  '💇': '理发',
  '🦷': '洗牙',
  '✈️': '旅行',
  '🎬': '看电影',
  '🍜': '吃大餐',
  '🛏️': '换床单',
  '🧹': '大扫除',
  '☎️': '给父母打电话',
  '🍻': '朋友聚会',
  '👕': '买衣服',
  '🩺': '体检',
  '🩸': '献血',
  '🏃': '跑步',
  '📚': '看书',
  '🎮': '打游戏',
  '🎵': '听音乐',
  '🐶': '遛狗',
  '🐱': '喂猫',
  '🌱': '浇花',
  '☕': '喝咖啡',
  '🍰': '吃甜点',
  '🛒': '逛超市',
  '🧺': '洗衣服',
  '🚿': '洗澡',
  '💊': '吃药',
  '🏊': '游泳',
  '⛰️': '爬山',
  '🎨': '画画',
  '🎂': '过生日',
  '📦': '收快递',
  '🧳': '收拾行李',
  '🚗': '洗车',
  '🎧': '听播客',
  '📷': '拍照',
  '🪥': '换牙刷',
  '🧴': '护肤',
  '💅': '做美甲',
  '🌙': '早睡',
  '🏠': '整理房间',
  '⭐️': '纪念日',
};

/// 图标面板的可选项，与 [emojiDefaultNames] 一一对应。
final List<String> emojiChoices =
    emojiDefaultNames.keys.toList(growable: false);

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
