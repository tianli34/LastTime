import 'package:flutter/widgets.dart';

import '../data/app_repository.dart';
import '../data/data_transfer.dart';
import '../data/presets.dart';
import '../l10n/l10n.dart';
import '../models/category_usage.dart';
import '../models/emoji_usage.dart';
import '../models/item.dart';
import '../models/item_record.dart';
import '../models/item_stats.dart';
import '../utils/dates.dart';
import '../utils/emoji_input.dart';

class AppState extends ChangeNotifier {
  AppState(this._repository);

  static const _localeSetting = 'locale';

  final AppRepository _repository;

  final List<Item> _items = [];
  final Map<int, List<ItemRecord>> _recordsByItem = {};
  final Map<String, CategoryUsage> _categoryUsage = {};
  final Map<String, EmojiUsage> _emojiUsage = {};
  final Set<String> _hiddenEmojis = {};
  Locale? _locale;
  bool _ready = false;
  int _dataVersion = 0;

  bool get isReady => _ready;

  int get dataVersion => _dataVersion;

  /// 用户在应用里选定的界面语言，null 表示跟随系统。
  Locale? get locale => _locale;

  Future<void> setLocale(Locale? locale) async {
    if (locale == _locale) return;
    _locale = locale;
    // 语言不影响事项和记录，不走 _notify()，免得热力图重新查询。
    notifyListeners();
    await _repository.saveSetting(_localeSetting, locale?.toLanguageTag());
  }

  List<Item> get items => List.unmodifiable(_items);

  List<ItemRecord> get allRecords {
    final records = [
      for (final itemRecords in _recordsByItem.values) ...itemRecords,
    ];
    records.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.createdAt.compareTo(b.createdAt);
    });
    return records;
  }

  List<Item> get activeItems =>
      _items.where((item) => !item.archived).toList(growable: false);

  List<Item> get archivedItems =>
      _items.where((item) => item.archived).toList(growable: false);

  /// 可选分类：内置分类 + 曾经自定义过的分类 + 已有事项在用（含导入）的分类，
  /// 按「最近选过 → 选得最多 → 内置顺序」排列。
  List<String> get categoryCandidates {
    return orderCategoryCandidates(
      [
        ...itemCategories,
        ..._categoryUsage.keys,
        for (final item in _items) item.category,
      ],
      _categoryUsage,
      fixedOrder: itemCategories,
    );
  }

  /// 用户主动选中某个分类时调用：立即上浮，并持久化到数据库。
  Future<void> noteCategoryUsed(String name) async {
    final category = name.trim();
    if (category.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final current = _categoryUsage[category];
    _categoryUsage[category] =
        (current ?? CategoryUsage(name: category, useCount: 0, lastUsedAt: 0))
            .copyWith(useCount: (current?.useCount ?? 0) + 1, lastUsedAt: now);
    _notify();
    final saved = await _repository.bumpCategoryUsage(category);
    _categoryUsage[category] = saved;
    _notify();
  }

  /// 用户自己添加过的图标（不含内置图标），按「最近用过」排列。
  List<String> get customEmojis {
    final builtIn = emojiChoices.toSet();
    return [
      for (final emoji in orderCustomEmojis(_emojiUsage.values))
        if (!builtIn.contains(emoji)) emoji,
    ];
  }

  /// 被用户从候选面板移除的内置图标，按字母序稳定排列。
  List<String> get hiddenEmojis => _hiddenEmojis.toList()..sort();

  bool get hasHiddenEmojis => _hiddenEmojis.isNotEmpty;

  /// 图标面板候选：内置图标保持原有顺序，自定义图标排在其后，已移除的不出现。
  List<String> get emojiCandidates => visibleEmojiCandidates(
    builtIn: emojiChoices,
    custom: customEmojis,
    hidden: _hiddenEmojis,
  );

  /// 用户添加 / 选中图标时调用：立即出现在候选里，并持久化。
  /// 内置图标本来就在面板上，只需要处理「曾经被移除、现在又用了」的情况。
  Future<void> noteEmojiUsed(String rawEmoji) async {
    final emoji = rawEmoji.trim();
    if (emoji.isEmpty) return;
    if (emojiChoices.contains(emoji)) {
      if (!_hiddenEmojis.remove(emoji)) return;
      _notify();
      await _repository.removeHiddenEmoji(emoji);
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final current = _emojiUsage[emoji];
    _emojiUsage[emoji] =
        (current ?? EmojiUsage(emoji: emoji, useCount: 0, lastUsedAt: 0))
            .copyWith(useCount: (current?.useCount ?? 0) + 1, lastUsedAt: now);
    _notify();
    final saved = await _repository.bumpEmojiUsage(emoji);
    _emojiUsage[emoji] = saved;
    _notify();
  }

  /// 移除图标候选：自定义图标直接删记录，内置图标记进隐藏表。
  /// 已经在用它的事项不受影响。
  Future<void> removeEmoji(String emoji) async {
    final text = emoji.trim();
    if (text.isEmpty) return;
    if (emojiChoices.contains(text)) {
      if (!_hiddenEmojis.add(text)) return;
      _notify();
      await _repository.addHiddenEmoji(text);
      return;
    }
    if (_emojiUsage.remove(text) == null) return;
    _notify();
    await _repository.deleteEmojiUsage(text);
  }

  /// 找回被移除的内置图标（自定义图标删掉就是删掉了，不在此列）。
  Future<void> restoreHiddenEmojis() async {
    if (_hiddenEmojis.isEmpty) return;
    _hiddenEmojis.clear();
    _notify();
    await _repository.clearHiddenEmojis();
  }

  Item? itemById(int id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> load() async {
    final items = await _repository.loadItems();
    final records = await _repository.loadRecords();
    final categoryUsage = await _repository.loadCategoryUsage();
    final emojiUsage = await _repository.loadEmojiUsage();
    final hiddenEmojis = await _repository.loadHiddenEmojis();
    final localeTag = await _repository.loadSetting(_localeSetting);

    _categoryUsage
      ..clear()
      ..addEntries(categoryUsage.map((entry) => MapEntry(entry.name, entry)));
    _emojiUsage
      ..clear()
      ..addEntries(emojiUsage.map((entry) => MapEntry(entry.emoji, entry)));
    _hiddenEmojis
      ..clear()
      ..addAll(hiddenEmojis);
    _items
      ..clear()
      ..addAll(items);
    _recordsByItem.clear();
    for (final record in records) {
      (_recordsByItem[record.itemId] ??= <ItemRecord>[]).add(record);
    }
    for (final itemId in _recordsByItem.keys.toList()) {
      _sortRecords(itemId);
    }
    // 存的语言如果已经不再支持，就回到跟随系统。
    _locale = AppLocalizations.supportedLocales
        .where((locale) => locale.toLanguageTag() == localeTag)
        .firstOrNull;
    _ready = true;
    _notify();
  }

  List<ItemRecord> recordsFor(int itemId) {
    final list = _recordsByItem[itemId];
    if (list == null) return const [];
    return List.unmodifiable(list);
  }

  List<ItemRecord> recordsDescending(int itemId) =>
      recordsFor(itemId).reversed.toList(growable: false);

  ItemStats statsFor(Item item, {DateTime? today}) {
    return ItemStats.fromRecords(
      _recordsByItem[item.id] ?? const [],
      today: today ?? todayOnly(),
      expectedDays: item.expectedDays,
    );
  }

  Future<Item> addItem(Item item) async {
    final saved = await _repository.insertItem(item);
    _items.add(saved);
    _sortItems();
    _notify();
    return saved;
  }

  Future<List<Item>> addItems(List<Item> items) async {
    final saved = await _repository.insertItems(items);
    _items.addAll(saved);
    _sortItems();
    _notify();
    return saved;
  }

  Future<void> updateItem(Item item) async {
    await _repository.updateItem(item);
    final index = _items.indexWhere((entry) => entry.id == item.id);
    if (index >= 0) {
      _items[index] = item;
    } else {
      _items.add(item);
    }
    _notify();
  }

  Future<void> deleteItem(Item item) async {
    final id = item.id;
    if (id == null) return;
    await _repository.deleteItem(id);
    _items.removeWhere((entry) => entry.id == id);
    _recordsByItem.remove(id);
    _notify();
  }

  Future<void> setArchived(Item item, bool archived) async {
    await updateItem(item.copyWith(archived: archived));
  }

  Future<ItemRecord> addRecord(ItemRecord record) async {
    final saved = await _repository.insertRecord(record);
    (_recordsByItem[record.itemId] ??= <ItemRecord>[]).add(saved);
    _sortRecords(record.itemId);
    _notify();
    return saved;
  }

  Future<ItemRecord> quickRecord(Item item, {DateTime? date}) {
    final now = DateTime.now();
    return addRecord(
      ItemRecord(itemId: item.id!, date: dateOnly(date ?? now), createdAt: now),
    );
  }

  Future<void> updateRecord(ItemRecord record) async {
    await _repository.updateRecord(record);
    final list = _recordsByItem[record.itemId];
    if (list != null) {
      final index = list.indexWhere((entry) => entry.id == record.id);
      if (index >= 0) list[index] = record;
    }
    _sortRecords(record.itemId);
    _notify();
  }

  Future<void> deleteRecord(int recordId, {required int itemId}) async {
    await _repository.deleteRecord(recordId);
    final list = _recordsByItem[itemId];
    if (list != null) {
      list.removeWhere((entry) => entry.id == recordId);
      if (list.isEmpty) _recordsByItem.remove(itemId);
    }
    _notify();
  }

  Future<Map<DateTime, int>> dailyCountsForYear(int year) {
    return _repository.loadDailyCounts(
      DateTime(year, 1, 1),
      DateTime(year, 12, 31),
    );
  }

  Future<ImportOutcome> importBundle(ImportBundle bundle) async {
    final existingByKey = <String, Item>{
      for (final item in _items) _itemKey(item): item,
    };
    final itemIdByKey = <String, int>{};
    final pending = <ImportItem>[];
    for (final entry in bundle.items) {
      final existing = existingByKey[_itemKey(entry.item)];
      final existingId = existing?.id;
      if (existingId != null) {
        itemIdByKey[entry.key] = existingId;
      } else {
        pending.add(entry);
      }
    }

    if (pending.isNotEmpty) {
      final saved = await _repository.insertItems([
        for (final entry in pending) entry.item,
      ]);
      for (var index = 0; index < saved.length; index++) {
        final item = saved[index];
        itemIdByKey[pending[index].key] = item.id!;
        _items.add(item);
        existingByKey[_itemKey(item)] = item;
      }
      _sortItems();
      // 备份里带过来的自定义图标也补进候选，换设备后仍可复用。
      for (final emoji in {
        for (final entry in pending) entry.item.emoji.trim(),
      }) {
        // 只把真正的 emoji 收进候选，避免导入文件里混入的文字污染图标面板。
        if (normalizeCustomEmoji(emoji) != null) {
          await noteEmojiUsed(emoji);
        }
      }
    }

    final seen = <String>{for (final record in allRecords) _recordKey(record)};
    final toInsert = <ItemRecord>[];
    var skipped = 0;
    for (final entry in bundle.records) {
      final itemId = itemIdByKey[entry.itemKey];
      if (itemId == null) {
        skipped++;
        continue;
      }
      final source = entry.record;
      final record = ItemRecord(
        itemId: itemId,
        date: source.date,
        note: source.note,
        cost: source.cost,
        location: source.location,
        photoBase64: source.photoBase64,
        rating: source.rating,
        createdAt: source.createdAt,
      );
      if (!seen.add(_recordKey(record))) {
        skipped++;
        continue;
      }
      toInsert.add(record);
    }

    if (toInsert.isNotEmpty) {
      final saved = await _repository.insertRecords(toInsert);
      for (final record in saved) {
        (_recordsByItem[record.itemId] ??= <ItemRecord>[]).add(record);
      }
      for (final itemId in toInsert.map((record) => record.itemId).toSet()) {
        _sortRecords(itemId);
      }
    }

    _notify();
    return ImportOutcome(
      itemsAdded: pending.length,
      recordsAdded: toInsert.length,
      recordsSkipped: skipped,
    );
  }

  void _notify() {
    _dataVersion++;
    notifyListeners();
  }

  String _itemKey(Item item) =>
      '${item.name.trim().toLowerCase()}\u0000'
      '${categoryFromLabel(item.category).toLowerCase()}';

  String _recordKey(ItemRecord record) =>
      '${record.itemId}\u0000${isoDate(record.date)}\u0000'
      '${record.createdAt.millisecondsSinceEpoch}';

  void _sortItems() {
    _items.sort((a, b) {
      final byCreated = a.createdAt.compareTo(b.createdAt);
      if (byCreated != 0) return byCreated;
      return (a.id ?? 0).compareTo(b.id ?? 0);
    });
  }

  void _sortRecords(int itemId) {
    _recordsByItem[itemId]?.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.createdAt.compareTo(b.createdAt);
    });
  }
}
