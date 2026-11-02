import 'package:flutter/foundation.dart';

import '../data/app_repository.dart';
import '../models/item.dart';
import '../models/item_record.dart';
import '../models/item_stats.dart';
import '../utils/dates.dart';

class AppState extends ChangeNotifier {
  AppState(this._repository);

  final AppRepository _repository;

  final List<Item> _items = [];
  final Map<int, List<ItemRecord>> _recordsByItem = {};
  bool _ready = false;

  bool get isReady => _ready;

  List<Item> get items => List.unmodifiable(_items);

  List<Item> get activeItems =>
      _items.where((item) => !item.archived).toList(growable: false);

  List<Item> get archivedItems =>
      _items.where((item) => item.archived).toList(growable: false);

  Item? itemById(int id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> load() async {
    final items = await _repository.loadItems();
    final records = await _repository.loadRecords();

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
    _ready = true;
    notifyListeners();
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
    notifyListeners();
    return saved;
  }

  Future<List<Item>> addItems(List<Item> items) async {
    final saved = await _repository.insertItems(items);
    _items.addAll(saved);
    _sortItems();
    notifyListeners();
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
    notifyListeners();
  }

  Future<void> deleteItem(Item item) async {
    final id = item.id;
    if (id == null) return;
    await _repository.deleteItem(id);
    _items.removeWhere((entry) => entry.id == id);
    _recordsByItem.remove(id);
    notifyListeners();
  }

  Future<void> setArchived(Item item, bool archived) async {
    await updateItem(item.copyWith(archived: archived));
  }

  Future<ItemRecord> addRecord(ItemRecord record) async {
    final saved = await _repository.insertRecord(record);
    (_recordsByItem[record.itemId] ??= <ItemRecord>[]).add(saved);
    _sortRecords(record.itemId);
    notifyListeners();
    return saved;
  }

  Future<ItemRecord> quickRecord(Item item, {DateTime? date}) {
    final now = DateTime.now();
    return addRecord(
      ItemRecord(
        itemId: item.id!,
        date: dateOnly(date ?? now),
        createdAt: now,
      ),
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
    notifyListeners();
  }

  Future<void> deleteRecord(int recordId, {required int itemId}) async {
    await _repository.deleteRecord(recordId);
    final list = _recordsByItem[itemId];
    if (list != null) {
      list.removeWhere((entry) => entry.id == recordId);
      if (list.isEmpty) _recordsByItem.remove(itemId);
    }
    notifyListeners();
  }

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
