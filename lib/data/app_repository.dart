import 'package:sqflite_common/sqlite_api.dart';

import '../models/category_usage.dart';
import '../models/emoji_usage.dart';
import '../models/item.dart';
import '../models/item_record.dart';
import '../utils/dates.dart';
import 'app_database.dart';

class AppRepository {
  AppRepository(this._db);

  final Database _db;

  static Future<AppRepository> open() async {
    final db = await AppDatabase.open();
    return AppRepository(db);
  }

  Future<List<Item>> loadItems() async {
    final rows = await _db.query('items', orderBy: 'created_at ASC, id ASC');
    return rows.map(Item.fromMap).toList();
  }

  Future<List<ItemRecord>> loadRecords() async {
    final rows = await _db.query(
      'records',
      orderBy: 'date ASC, created_at ASC, id ASC',
    );
    return rows.map(ItemRecord.fromMap).toList();
  }

  Future<Item> insertItem(Item item) async {
    final id = await _db.insert('items', item.toMap());
    return item.copyWith(id: id);
  }

  Future<List<Item>> insertItems(List<Item> items) async {
    final inserted = <Item>[];
    await _db.transaction((txn) async {
      for (final item in items) {
        final id = await txn.insert('items', item.toMap());
        inserted.add(item.copyWith(id: id));
      }
    });
    return inserted;
  }

  Future<void> updateItem(Item item) async {
    await _db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteItem(int id) async {
    await _db.transaction((txn) async {
      await txn.delete('records', where: 'item_id = ?', whereArgs: [id]);
      await txn.delete('items', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<ItemRecord> insertRecord(ItemRecord record) async {
    final id = await _db.insert('records', record.toMap());
    return record.copyWith(id: id);
  }

  Future<List<ItemRecord>> insertRecords(List<ItemRecord> records) async {
    final inserted = <ItemRecord>[];
    await _db.transaction((txn) async {
      for (final record in records) {
        final id = await txn.insert('records', record.toMap());
        inserted.add(record.copyWith(id: id));
      }
    });
    return inserted;
  }

  Future<Map<DateTime, int>> loadDailyCounts(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _db.rawQuery(
      'SELECT date, COUNT(*) AS total FROM records '
      'WHERE date >= ? AND date <= ? GROUP BY date',
      [isoDate(start), isoDate(end)],
    );
    return {
      for (final row in rows)
        parseIsoDate(row['date'] as String): (row['total'] as num).toInt(),
    };
  }

  Future<void> updateRecord(ItemRecord record) async {
    await _db.update(
      'records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> deleteRecord(int id) async {
    await _db.delete('records', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CategoryUsage>> loadCategoryUsage() async {
    final rows = await _db.query('category_usage');
    return rows.map(CategoryUsage.fromMap).toList();
  }

  /// 记一次「选中了某个分类」，自定义分类因此得以长期保留在候选列表里。
  Future<CategoryUsage> bumpCategoryUsage(String name) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.transaction((txn) async {
      final rows = await txn.query(
        'category_usage',
        where: 'name = ?',
        whereArgs: [name],
      );
      if (rows.isEmpty) {
        final created = CategoryUsage(name: name, useCount: 1, lastUsedAt: now);
        await txn.insert(
          'category_usage',
          created.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        return created;
      }
      final current = CategoryUsage.fromMap(rows.first);
      final updated = current.copyWith(
        useCount: current.useCount + 1,
        lastUsedAt: now,
      );
      await txn.update(
        'category_usage',
        updated.toMap(),
        where: 'name = ?',
        whereArgs: [name],
      );
      return updated;
    });
  }

  Future<List<EmojiUsage>> loadEmojiUsage() async {
    final rows = await _db.query('emoji_usage');
    return rows.map(EmojiUsage.fromMap).toList();
  }

  /// 记一次「添加 / 选中了某个自定义图标」，让它长期留在候选列表里。
  Future<EmojiUsage> bumpEmojiUsage(String emoji) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.transaction((txn) async {
      final rows = await txn.query(
        'emoji_usage',
        where: 'emoji = ?',
        whereArgs: [emoji],
      );
      if (rows.isEmpty) {
        final created = EmojiUsage(emoji: emoji, useCount: 1, lastUsedAt: now);
        await txn.insert(
          'emoji_usage',
          created.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        return created;
      }
      final current = EmojiUsage.fromMap(rows.first);
      final updated = current.copyWith(
        useCount: current.useCount + 1,
        lastUsedAt: now,
      );
      await txn.update(
        'emoji_usage',
        updated.toMap(),
        where: 'emoji = ?',
        whereArgs: [emoji],
      );
      return updated;
    });
  }

  /// 移除自定义图标候选；已使用它的事项不受影响。
  Future<void> deleteEmojiUsage(String emoji) async {
    await _db.delete('emoji_usage', where: 'emoji = ?', whereArgs: [emoji]);
  }

  /// 被用户移除的内置图标。
  Future<List<String>> loadHiddenEmojis() async {
    final rows = await _db.query('hidden_emoji');
    return [for (final row in rows) row['emoji'] as String];
  }

  Future<void> addHiddenEmoji(String emoji) async {
    await _db.insert('hidden_emoji', {
      'emoji': emoji,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeHiddenEmoji(String emoji) async {
    await _db.delete('hidden_emoji', where: 'emoji = ?', whereArgs: [emoji]);
  }

  /// 恢复默认图标：清掉全部隐藏记录。
  Future<void> clearHiddenEmojis() async {
    await _db.delete('hidden_emoji');
  }

  Future<String?> loadSetting(String key) async {
    final rows = await _db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  /// [value] 传 null 表示恢复默认值。
  Future<void> saveSetting(String key, String? value) async {
    if (value == null) {
      await _db.delete('settings', where: 'key = ?', whereArgs: [key]);
      return;
    }
    await _db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
