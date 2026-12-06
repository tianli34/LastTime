import 'package:sqflite_common/sqlite_api.dart';

import 'database_factory.dart';

class AppDatabase {
  static const _fileName = 'last_time.db';

  static const _createCategoryUsageTable = '''
    CREATE TABLE IF NOT EXISTS category_usage (
      name TEXT PRIMARY KEY,
      use_count INTEGER NOT NULL DEFAULT 0,
      last_used_at INTEGER NOT NULL DEFAULT 0
    )
  ''';

  static const _createEmojiUsageTable = '''
    CREATE TABLE IF NOT EXISTS emoji_usage (
      emoji TEXT PRIMARY KEY,
      use_count INTEGER NOT NULL DEFAULT 0,
      last_used_at INTEGER NOT NULL DEFAULT 0
    )
  ''';

  static Future<Database> open() {
    return platformDatabaseFactory.openDatabase(
      _fileName,
      options: OpenDatabaseOptions(
        version: 3,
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
          await db.execute(_createCategoryUsageTable);
          await db.execute(_createEmojiUsageTable);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // v1 的数据库没有分类使用记录表，老数据里的自定义分类
          // 会由 AppState 从已有事项中汇总，无需回填。
          if (oldVersion < 2) {
            await db.execute(_createCategoryUsageTable);
          }
          // v2 之前没有自定义图标表；已有事项的 emoji 本身就存在 items 里，
          // 编辑该事项时会由页面补进候选列表，同样无需回填。
          if (oldVersion < 3) {
            await db.execute(_createEmojiUsageTable);
          }
        },
      ),
    );
  }
}
