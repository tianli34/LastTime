import 'package:sqflite_common/sqlite_api.dart';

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
}
