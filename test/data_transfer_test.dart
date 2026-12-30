import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/data/data_transfer.dart';
import 'package:last_time/l10n/l10n.dart';
import 'package:last_time/models/item.dart';
import 'package:last_time/models/item_record.dart';

final _item = Item(
  id: 7,
  name: '理发',
  emoji: '💇',
  colorValue: 0xFFC2704F,
  category: '个人护理',
  expectedDays: 30,
  createdAt: DateTime(2026, 1, 2, 9),
);

final _records = [
  ItemRecord(
    id: 11,
    itemId: 7,
    date: DateTime(2026, 10, 26),
    note: '剪短一点，顺便聊了聊',
    cost: 35,
    location: '楼下',
    rating: 4,
    createdAt: DateTime(2026, 10, 26, 18, 30),
  ),
  ItemRecord(
    id: 12,
    itemId: 7,
    date: DateTime(2026, 11, 1),
    note: '带"引号", 还有逗号\n和换行',
    createdAt: DateTime(2026, 11, 1, 10),
  ),
];

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('JSON 导出后可以完整解析', () {
    final text = DataTransfer.encodeJson([_item], _records);
    final bundle = DataTransfer.parse(text);

    expect(bundle.format, 'JSON');
    expect(bundle.items, hasLength(1));
    expect(bundle.records, hasLength(2));

    final parsedItem = bundle.items.single;
    expect(parsedItem.key, 'id:7');
    expect(parsedItem.item.name, '理发');
    expect(parsedItem.item.expectedDays, 30);
    expect(parsedItem.item.colorValue, 0xFFC2704F);

    final parsedRecord = bundle.records.first;
    expect(parsedRecord.itemKey, 'id:7');
    expect(parsedRecord.record.date, DateTime(2026, 10, 26));
    expect(parsedRecord.record.note, '剪短一点，顺便聊了聊');
    expect(parsedRecord.record.cost, 35);
    expect(parsedRecord.record.rating, 4);
  });

  test('CSV 导出后可以还原引号、逗号与换行', () {
    final text = DataTransfer.encodeCsv([_item], _records, zh);
    final bundle = DataTransfer.parse(text);

    expect(bundle.format, 'CSV');
    expect(bundle.items, hasLength(1));
    expect(bundle.records, hasLength(2));

    final item = bundle.items.single.item;
    expect(item.name, '理发');
    expect(item.emoji, '💇');
    expect(item.category, '个人护理');
    expect(item.expectedDays, 30);

    final second = bundle.records[1].record;
    expect(second.note, '带"引号", 还有逗号\n和换行');
    expect(second.createdAt, DateTime(2026, 11, 1, 10));
    expect(bundle.records.first.record.cost, 35);
  });

  test('每种语言导出的 CSV 都能导回来，内置分类还原成同一个存储值', () {
    for (final l10n in allLocalizations) {
      final text = DataTransfer.encodeCsv([_item], _records, l10n);
      final bundle = DataTransfer.parse(text);
      final item = bundle.items.single.item;
      final record = bundle.records.first.record;
      expect(item.emoji, '💇', reason: l10n.localeName);
      expect(item.category, '个人护理', reason: l10n.localeName);
      expect(record.date, DateTime(2026, 10, 26), reason: l10n.localeName);
      expect(record.note, '剪短一点，顺便聊了聊', reason: l10n.localeName);
      expect(record.cost, 35, reason: l10n.localeName);
      expect(record.location, '楼下', reason: l10n.localeName);
      expect(record.rating, 4, reason: l10n.localeName);
      expect(
        record.createdAt,
        DateTime(2026, 10, 26, 18, 30),
        reason: l10n.localeName,
      );
    }
  });

  test('英文 CSV 的表头和内置分类是英文，预设事项照样能认出来', () {
    final text = DataTransfer.encodeCsv([_item], _records, en);
    expect(
      text.split('\n').first,
      'Item,Icon,Category,Date,Note,Cost,Location,Rating,Recorded at',
    );
    expect(text, contains('理发,💇,Personal care,2026-10-26'));

    const csv = 'name,date\nHaircut,2026-01-05\n';
    final item = DataTransfer.parse(csv).items.single.item;
    expect(item.emoji, '💇');
    expect(item.expectedDays, 30);
    expect(item.category, '其他');
  });

  test('CSV 可以按名称与分类聚合成事项', () {
    const csv = '事项,分类,日期,备注\n洗牙,健康,2026-01-05,第一次\n洗牙,健康,2026-07-05,\n';
    final bundle = DataTransfer.parse(csv);

    expect(bundle.items, hasLength(1));
    expect(bundle.items.single.item.name, '洗牙');
    expect(bundle.items.single.item.expectedDays, 180);
    expect(bundle.records, hasLength(2));
  });

  test('缺少必要列或日期无效时给出提示', () {
    expect(
      () => DataTransfer.parse('名字,日期\n理发,2026-01-01'),
      throwsA(isA<DataTransferException>()),
    );
    expect(
      () => DataTransfer.parse('事项,日期\n理发,不是日期'),
      throwsA(isA<DataTransferException>()),
    );
  });

  test('拒绝来自更高版本的 JSON 备份', () {
    const json = '{"version": 99, "items": []}';
    expect(
      () => DataTransfer.parse(json),
      throwsA(
        isA<DataTransferException>().having(
          (error) => error.messageIn(zh),
          'message',
          contains('升级'),
        ),
      ),
    );
  });

  test('JSON 备份里不设图标的事项导入后仍然不带图标', () {
    final text = DataTransfer.encodeJson([
      Item(
        id: 3,
        name: '随手记一下',
        emoji: '',
        colorValue: 0xFFC2704F,
        category: '其他',
        createdAt: DateTime(2026, 3, 1),
      ),
    ], const []);
    final item = DataTransfer.parse(text).items.single.item;
    expect(item.emoji, '');
    expect(item.hasEmoji, isFalse);
  });

  test('老备份里整条没有 emoji 字段时给个兜底图标', () {
    const json = '{"version": 1, "items": [{"name": "理发", "category": "其他"}]}';
    final item = DataTransfer.parse(json).items.single.item;
    expect(item.emoji, '📌');
  });
}
