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
