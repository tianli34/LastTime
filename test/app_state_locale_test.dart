import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:last_time/data/app_repository.dart';
import 'package:last_time/data/data_transfer.dart';
import 'package:last_time/models/category_usage.dart';
import 'package:last_time/models/emoji_usage.dart';
import 'package:last_time/models/item.dart';
import 'package:last_time/models/item_record.dart';
import 'package:last_time/state/app_state.dart';

class _FakeRepository implements AppRepository {
  _FakeRepository({this.items = const [], Map<String, String>? settings})
    : settings = settings ?? {};

  final List<Item> items;
  final Map<String, String> settings;

  @override
  Future<List<Item>> loadItems() async => items;

  @override
  Future<List<ItemRecord>> loadRecords() async => [];

  @override
  Future<List<CategoryUsage>> loadCategoryUsage() async => [];

  @override
  Future<List<EmojiUsage>> loadEmojiUsage() async => [];

  @override
  Future<List<String>> loadHiddenEmojis() async => [];

  @override
  Future<List<ItemRecord>> insertRecords(List<ItemRecord> records) async =>
      records;

  @override
  Future<String?> loadSetting(String key) async => settings[key];

  @override
  Future<void> saveSetting(String key, String? value) async {
    if (value == null) {
      settings.remove(key);
    } else {
      settings[key] = value;
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('没选过语言时跟随系统', () async {
    final state = AppState(_FakeRepository());
    await state.load();
    expect(state.locale, isNull);
  });

  test('选过的语言会记住，也能改回跟随系统', () async {
    final repository = _FakeRepository();
    final state = AppState(repository);
    await state.load();

    var notified = 0;
    state.addListener(() => notified++);
    await state.setLocale(const Locale('en'));
    expect(state.locale, const Locale('en'));
    expect(notified, 1);

    final reopened = AppState(repository);
    await reopened.load();
    expect(reopened.locale, const Locale('en'));

    await reopened.setLocale(null);
    expect(repository.settings, isEmpty);
  });

  test('存着的语言已不再支持时回到跟随系统', () async {
    final state = AppState(_FakeRepository(settings: {'locale': 'xx'}));
    await state.load();
    expect(state.locale, isNull);
  });

  test('切换语言后导出的 CSV 仍合并到原来的事项', () async {
    Item item(int id, String name, String category) => Item(
      id: id,
      name: name,
      emoji: '',
      colorValue: 0xFFC2704F,
      category: category,
      createdAt: DateTime(2026),
    );
    final state = AppState(
      _FakeRepository(
        items: [
          item(1, 'Checkup', '健康'),
          // 用户在中文界面里自己建过的同名英文分类，也不该被拆成两件。
          item(2, 'Vaccine', 'Health'),
        ],
      ),
    );
    await state.load();

    const csv =
        'Item,Category,Date\n'
        'Checkup,Health,2026-01-05\n'
        'Vaccine,Health,2026-01-06\n';
    final outcome = await state.importBundle(DataTransfer.parse(csv));
    expect(outcome.itemsAdded, 0);
    expect(outcome.recordsAdded, 2);
    expect(state.recordsFor(1), hasLength(1));
    expect(state.recordsFor(2), hasLength(1));
  });
}
