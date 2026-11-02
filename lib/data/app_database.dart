import 'package:sqflite_common/sqlite_api.dart';

import 'database_factory.dart';

class AppDatabase {
  static const _fileName = 'last_time.db';

  static Future<Database> open() {
    return platformDatabaseFactory.openDatabase(
      _fileName,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              emoji TEXT NOT NULL,
              color INTEGER NOT NULL,
              category TEXT NOT NULL,
              expected_days INTEGER,
              show_status INTEGER NOT NULL DEFAULT 1,
              reminder_on INTEGER NOT NULL DEFAULT 0,
              archived INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE records (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              item_id INTEGER NOT NULL REFERENCES items(id) ON DELETE CASCADE,
              date TEXT NOT NULL,
              note TEXT,
              cost REAL,
              location TEXT,
              photo TEXT,
              rating INTEGER,
              created_at INTEGER NOT NULL
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_records_item_date ON records(item_id, date)',
          );
        },
      ),
    );
  }
}
