import 'dart:convert';

import '../l10n/l10n.dart';
import '../models/item.dart';
import '../models/item_record.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';
import 'presets.dart';

class DataTransferException implements Exception {
  DataTransferException(this.messageIn);

  /// 解析时不知道界面语言，等到展示时再取对应语言的提示。
  final String Function(AppLocalizations l10n) messageIn;

  @override
  String toString() => messageIn(allLocalizations.first);
}

class ImportItem {
  const ImportItem({required this.key, required this.item});

  final String key;
  final Item item;
}

class ImportRecord {
  const ImportRecord({required this.itemKey, required this.record});

  final String itemKey;
  final ItemRecord record;
}

class ImportBundle {
  const ImportBundle({
    required this.format,
    required this.items,
    required this.records,
  });

  final String format;
  final List<ImportItem> items;
  final List<ImportRecord> records;
}

class ImportOutcome {
  const ImportOutcome({
    required this.itemsAdded,
    required this.recordsAdded,
    required this.recordsSkipped,
  });

  final int itemsAdded;
  final int recordsAdded;
  final int recordsSkipped;
}

class DataTransfer {
  static const jsonFormat = 'last_time.backup';
  static const schemaVersion = 1;

  static String encodeJson(
    List<Item> items,
    List<ItemRecord> records, {
    DateTime? exportedAt,
  }) {
    final payload = <String, Object?>{
      'format': jsonFormat,
      'version': schemaVersion,
      'exported_at': (exportedAt ?? DateTime.now()).toIso8601String(),
      'items': [for (final item in items) _itemToJson(item)],
      'records': [for (final record in records) _recordToJson(record)],
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static Map<String, Object?> _itemToJson(Item item) {
    return {
      'id': item.id,
      'name': item.name,
      'emoji': item.emoji,
      'color': item.colorValue,
      'category': item.category,
      'expected_days': item.expectedDays,
      'show_status': item.showStatus,
      'reminder_on': item.reminderOn,
      'archived': item.archived,
      'created_at': item.createdAt.toIso8601String(),
    };
  }

  static Map<String, Object?> _recordToJson(ItemRecord record) {
    return {
      'item_id': record.itemId,
      'date': isoDate(record.date),
      'note': record.note,
      'cost': record.cost,
      'location': record.location,
      'photo': record.photoBase64,
      'rating': record.rating,
      'created_at': record.createdAt.toIso8601String(),
    };
  }

  /// CSV 是给人看的，表头和内置分类都跟随界面语言；导入时各种语言都认得。
  static String encodeCsv(
    List<Item> items,
    List<ItemRecord> records,
    AppLocalizations l10n,
  ) {
    final itemsById = {
      for (final item in items)
        if (item.id != null) item.id!: item,
    };
    final buffer = StringBuffer()
      ..writeln(
        [
          l10n.csvHeaderItem,
          l10n.csvHeaderIcon,
          l10n.csvHeaderCategory,
          l10n.csvHeaderDate,
          l10n.csvHeaderNote,
          l10n.csvHeaderCost,
          l10n.csvHeaderLocation,
          l10n.csvHeaderRating,
          l10n.csvHeaderRecordedAt,
        ].join(','),
      );
    for (final record in records) {
      final item = itemsById[record.itemId];
      if (item == null) continue;
      buffer.writeln(
        [
          _csvCell(item.name),
          _csvCell(item.emoji),
          _csvCell(categoryLabel(l10n, item.category)),
          isoDate(record.date),
          _csvCell(record.note),
          record.cost == null ? '' : formatCostInput(record.cost),
          _csvCell(record.location),
          record.rating?.toString() ?? '',
          record.createdAt.toIso8601String(),
        ].join(','),
      );
    }
    return buffer.toString();
  }

  static String _csvCell(Object? value) {
    final text = value?.toString() ?? '';
    if (text.contains(RegExp(r'[",\n\r]'))) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }

  static ImportBundle parse(String raw) {
    final text = raw.trim();
    if (text.isEmpty) {
      throw DataTransferException((l10n) => l10n.importErrorEmpty);
    }
    if (text.startsWith('{') || text.startsWith('[')) {
      return decodeJson(text);
    }
    return decodeCsv(text);
  }

  static ImportBundle decodeJson(String raw) {
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      throw DataTransferException((l10n) => l10n.importErrorInvalidJson);
    }
    if (decoded is! Map) {
      throw DataTransferException((l10n) => l10n.importErrorNotObject);
    }
    final version = decoded['version'];
    if (version is num && version > schemaVersion) {
      throw DataTransferException((l10n) => l10n.importErrorNewerVersion);
    }
    final rawItems = decoded['items'];
    if (rawItems is! List) {
      throw DataTransferException((l10n) => l10n.importErrorNoItems);
    }

    final items = <ImportItem>[];
    final usedKeys = <String>{};
    for (var index = 0; index < rawItems.length; index++) {
      final map = rawItems[index];
      if (map is! Map) {
        throw DataTransferException(
          (l10n) => l10n.importErrorInvalidItem(index + 1),
        );
      }
      final name = _textOrNull(map['name']);
      if (name == null) {
        throw DataTransferException(
          (l10n) => l10n.importErrorItemWithoutName(index + 1),
        );
      }
      final category = _textOrNull(map['category']) ?? fallbackCategory;
      final sourceId = map['id'];
      var key = sourceId == null ? 'item:$index' : 'id:$sourceId';
      var suffix = 1;
      while (!usedKeys.add(key)) {
        key = '${sourceId == null ? 'item' : 'id'}:$sourceId#$suffix';
        suffix++;
      }
      items.add(
        ImportItem(
          key: key,
          item: Item(
            name: name,
            emoji: _importEmoji(map['emoji']),
            colorValue: _intOrNull(map['color']) ?? _fallbackColor(name),
            category: category,
            expectedDays: _positiveInt(map['expected_days']),
            showStatus: _bool(map['show_status'], fallback: true),
            reminderOn: _bool(map['reminder_on'], fallback: false),
            archived: _bool(map['archived'], fallback: false),
            createdAt: _dateTime(map['created_at'], fallback: DateTime.now()),
          ),
        ),
      );
    }

    final records = <ImportRecord>[];
    final rawRecords = decoded['records'];
    if (rawRecords is List) {
      for (var index = 0; index < rawRecords.length; index++) {
        final map = rawRecords[index];
        if (map is! Map) {
          throw DataTransferException(
            (l10n) => l10n.importErrorInvalidRecord(index + 1),
          );
        }
        final date = _parseDate(map['date']);
        if (date == null) {
          throw DataTransferException(
            (l10n) => l10n.importErrorInvalidRecordDate(index + 1),
          );
        }
        final sourceItemId = map['item_id'] ?? map['itemId'];
        records.add(
          ImportRecord(
            itemKey: sourceItemId == null ? '' : 'id:$sourceItemId',
            record: ItemRecord(
              itemId: 0,
              date: date,
              note: _textOrNull(map['note']),
              cost: _doubleOrNull(map['cost']),
              location: _textOrNull(map['location']),
              photoBase64: _textOrNull(map['photo'] ?? map['photo_base64']),
              rating: _intOrNull(map['rating']),
              createdAt: _dateTime(
                map['created_at'],
                fallback: DateTime(date.year, date.month, date.day),
              ),
            ),
          ),
        );
      }
    }

    return ImportBundle(format: 'JSON', items: items, records: records);
  }

  static ImportBundle decodeCsv(String raw) {
    final rows = _parseCsv(raw.replaceFirst('\uFEFF', ''));
    if (rows.isEmpty) {
      throw DataTransferException((l10n) => l10n.importErrorEmptyCsv);
    }
    final header = [for (final cell in rows.first) cell.trim().toLowerCase()];
    final columnIndex = <String, int>{
      for (var index = 0; index < header.length; index++) header[index]: index,
    };
    int? column(
      String Function(AppLocalizations l10n) exportedHeader,
      List<String> aliases,
    ) {
      for (final name in [
        ...allLocalizations.map(exportedHeader),
        ...aliases,
      ]) {
        final index = columnIndex[name.toLowerCase()];
        if (index != null) return index;
      }
      return null;
    }

    final nameColumn = column((l10n) => l10n.csvHeaderItem, ['名称', 'name']);
    final dateColumn = column((l10n) => l10n.csvHeaderDate, const []);
    if (nameColumn == null || dateColumn == null) {
      throw DataTransferException(
        (l10n) => l10n.importErrorMissingColumns(
          l10n.csvHeaderItem,
          l10n.csvHeaderDate,
        ),
      );
    }
    final emojiColumn = column((l10n) => l10n.csvHeaderIcon, ['emoji']);
    final categoryColumn = column((l10n) => l10n.csvHeaderCategory, const []);
    final noteColumn = column((l10n) => l10n.csvHeaderNote, const []);
    final costColumn = column((l10n) => l10n.csvHeaderCost, ['费用']);
    final locationColumn = column((l10n) => l10n.csvHeaderLocation, const []);
    final ratingColumn = column((l10n) => l10n.csvHeaderRating, const []);
    final createdColumn = column((l10n) => l10n.csvHeaderRecordedAt, [
      '创建时间',
      'created_at',
      'createdAt',
    ]);

    final drafts = <String, _CsvItemDraft>{};
    final records = <ImportRecord>[];
    for (var index = 1; index < rows.length; index++) {
      final row = rows[index];
      if (row.every((cell) => cell.trim().isEmpty)) continue;
      String cell(int? columnIndex) {
        if (columnIndex == null || columnIndex >= row.length) return '';
        return row[columnIndex].trim();
      }

      final name = cell(nameColumn);
      final date = _parseDate(cell(dateColumn));
      if (name.isEmpty || date == null) {
        throw DataTransferException(
          (l10n) => l10n.importErrorInvalidRow(index + 1),
        );
      }
      final category = cell(categoryColumn).isEmpty
          ? fallbackCategory
          : categoryFromLabel(cell(categoryColumn));
      final key = 'csv:${name.toLowerCase()}|${category.toLowerCase()}';
      final emoji = cell(emojiColumn);
      final createdAt = _tryParseDateTime(cell(createdColumn)) ?? date;
      final draft = drafts.putIfAbsent(
        key,
        () => _CsvItemDraft(
          name: name,
          category: category,
          emoji: emoji,
          createdAt: createdAt,
        ),
      );
      if (draft.emoji.isEmpty && emoji.isNotEmpty) draft.emoji = emoji;
      if (createdAt.isBefore(draft.createdAt)) draft.createdAt = createdAt;

      records.add(
        ImportRecord(
          itemKey: key,
          record: ItemRecord(
            itemId: 0,
            date: date,
            note: _textOrNull(cell(noteColumn)),
            cost: _doubleOrNull(cell(costColumn)),
            location: _textOrNull(cell(locationColumn)),
            rating: _intOrNull(cell(ratingColumn)),
            createdAt: createdAt,
          ),
        ),
      );
    }

    if (records.isEmpty) {
      throw DataTransferException((l10n) => l10n.importErrorNoCsvRecords);
    }

    return ImportBundle(
      format: 'CSV',
      items: [
        for (final entry in drafts.entries)
          ImportItem(key: entry.key, item: entry.value.toItem()),
      ],
      records: records,
    );
  }

  static List<List<String>> _parseCsv(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;
    var index = 0;
    while (index < input.length) {
      final char = input[index];
      if (inQuotes) {
        if (char == '"') {
          if (index + 1 < input.length && input[index + 1] == '"') {
            field.write('"');
            index += 2;
            continue;
          }
          inQuotes = false;
          index++;
          continue;
        }
        field.write(char);
        index++;
        continue;
      }
      if (char == '"') {
        inQuotes = true;
        index++;
        continue;
      }
      if (char == ',') {
        row.add(field.toString());
        field.clear();
        index++;
        continue;
      }
      if (char == '\r') {
        index++;
        continue;
      }
      if (char == '\n') {
        row.add(field.toString());
        field.clear();
        rows.add(row);
        row = <String>[];
        index++;
        continue;
      }
      field.write(char);
      index++;
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      rows.add(row);
    }
    return rows;
  }

  static int _fallbackColor(String name) {
    final palette = AppColors.itemPalette;
    final index = name.hashCode.abs() % palette.length;
    return palette[index].toARGB32();
  }

  static String? _textOrNull(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  /// 备份里写明了 emoji 字段就照原样用，空字符串代表「这件事不设图标」；
  /// 只有整条记录缺失该字段时才给个兜底图标，避免老备份里的事项没图标可显示。
  static String _importEmoji(Object? value) {
    if (value is String) return value.trim();
    return '📌';
  }

  static double? _doubleOrNull(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final text = value.trim().replaceAll(RegExp(r'[¥￥,]'), '');
      if (text.isEmpty) return null;
      return double.tryParse(text);
    }
    return null;
  }

  static int? _intOrNull(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static int? _positiveInt(Object? value) {
    final parsed = _intOrNull(value);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  static bool _bool(Object? value, {required bool fallback}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final text = value.trim().toLowerCase();
      if (text == 'true' || text == '1' || text == '是') return true;
      if (text == 'false' || text == '0' || text == '否') return false;
    }
    return fallback;
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    final parts = text.replaceAll('/', '-').split('-');
    if (parts.length < 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2].split('T').first.split(' ').first);
    if (year == null || month == null || day == null) return null;
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  static DateTime? _tryParseDateTime(String value) {
    if (value.isEmpty) return null;
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
    return _parseDate(value);
  }

  static DateTime _dateTime(Object? value, {required DateTime fallback}) {
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    if (value is String) {
      return _tryParseDateTime(value.trim()) ?? fallback;
    }
    return fallback;
  }
}

class _CsvItemDraft {
  _CsvItemDraft({
    required this.name,
    required this.category,
    required this.emoji,
    required this.createdAt,
  });

  final String name;
  final String category;
  String emoji;
  DateTime createdAt;

  ItemPreset? get _preset {
    for (final preset in itemPresets) {
      if (allLocalizations.any((l10n) => preset.nameIn(l10n) == name)) {
        return preset;
      }
    }
    return null;
  }

  Item toItem() {
    final preset = _preset;
    return Item(
      name: name,
      emoji: emoji.isNotEmpty ? emoji : (preset?.emoji ?? '📌'),
      colorValue: preset?.color.toARGB32() ?? DataTransfer._fallbackColor(name),
      category: category,
      expectedDays: preset?.expectedDays,
      createdAt: createdAt,
    );
  }
}
