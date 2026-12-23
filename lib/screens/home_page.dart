import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/presets.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';
import '../widgets/emoji_tile.dart';
import '../widgets/item_card.dart';
import 'archived_page.dart';
import 'data_transfer_page.dart';
import 'item_detail_page.dart';
import 'item_edit_page.dart';
import 'record_edit_page.dart';
import 'report_page.dart';

enum HomeSort { longest, dueSoon, category }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HomeSort _sort = HomeSort.longest;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = _sortedItems(state);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    state: state,
                    onArchived: _openArchived,
                    onReport: _openReport,
                    onData: _openData,
                    onLanguage: _openLanguage,
                    onCreate: _createItem,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _SortRow(
                    sort: _sort,
                    count: items.length,
                    onChanged: (sort) => setState(() => _sort = sort),
                  ),
                ),
                if (state.activeItems.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      onTemplates: _openTemplates,
                      onCreate: _createItem,
                    ),
                  )
                else if (_sort == HomeSort.category)
                  ..._buildCategorySlivers(state)
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildDismissible(items[index]),
                        ),
                        childCount: items.length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Item> _sortedItems(AppState state) {
    final items = [...state.activeItems];
    switch (_sort) {
      case HomeSort.longest:
        items.sort((a, b) {
          final statsA = state.statsFor(a);
          final statsB = state.statsFor(b);
          if (statsA.lastDate == null && statsB.lastDate == null) {
            return a.name.compareTo(b.name);
          }
          if (statsA.lastDate == null) return -1;
          if (statsB.lastDate == null) return 1;
          final byDays = statsB.daysSince!.compareTo(statsA.daysSince!);
          return byDays != 0 ? byDays : a.name.compareTo(b.name);
        });
      case HomeSort.dueSoon:
        items.sort((a, b) {
          final dueA = state.statsFor(a).dueInDays;
          final dueB = state.statsFor(b).dueInDays;
          if (dueA == null && dueB == null) return a.name.compareTo(b.name);
          if (dueA == null) return 1;
          if (dueB == null) return -1;
          final byDue = dueA.compareTo(dueB);
          return byDue != 0 ? byDue : a.name.compareTo(b.name);
        });
      case HomeSort.category:
        items.sort((a, b) {
          final statsA = state.statsFor(a);
          final statsB = state.statsFor(b);
          final sinceA = statsA.daysSince ?? 1 << 30;
          final sinceB = statsB.daysSince ?? 1 << 30;
          final byDays = sinceB.compareTo(sinceA);
          return byDays != 0 ? byDays : a.name.compareTo(b.name);
        });
    }
    return items;
  }

  List<Widget> _buildCategorySlivers(AppState state) {
    final groups = <String, List<Item>>{};
    for (final item in _sortedItems(state)) {
      groups.putIfAbsent(item.category, () => <Item>[]).add(item);
    }
    final known = itemCategories.where(groups.containsKey).toList();
    final custom = groups.keys
        .where((category) => !itemCategories.contains(category))
        .toList()
      ..sort();
    final ordered = [...known, ...custom];

    return [
      for (final category in ordered) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
            child: Row(
              children: [
                Text(
                  categoryLabel(context.l10n, category),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  '${groups[category]!.length}',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 2),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildDismissible(groups[category]![index]),
              ),
              childCount: groups[category]!.length,
            ),
          ),
        ),
      ],
    ];
  }

  Widget _buildDismissible(Item item) {
    final state = context.read<AppState>();
    final stats = state.statsFor(item);
    return Dismissible(
      key: ValueKey('item-${item.id}'),
      direction: DismissDirection.endToStart,
      background: const SizedBox.shrink(),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 26),
        decoration: BoxDecoration(
          color: AppColors.clay,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              context.l10n.recordToday,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        await _quickRecord(item);
        return false;
      },
      child: ItemCard(
        item: item,
        stats: stats,
        onTap: () => _openDetail(item),
        onLongPress: () => _openRecordForm(item),
        onQuickRecord: () => _quickRecord(item),
      ),
    );
  }

  Future<void> _openDetail(Item item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id!)),
    );
  }

  Future<void> _createItem() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ItemEditPage()),
    );
  }

  Future<void> _openRecordForm(Item item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecordEditPage(item: item)),
    );
  }

  Future<void> _openTemplates() async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const FractionallySizedBox(
        heightFactor: 0.9,
        child: PresetPickerSheet(),
      ),
    );
  }

  Future<void> _quickRecord(Item item) async {
    final state = context.read<AppState>();
    if (state.statsFor(item).daysSince == 0) {
      _showAlreadyToday(item);
      return;
    }
    await _addToday(item);
  }

  Future<void> _addToday(Item item) async {
    final state = context.read<AppState>();
    HapticFeedback.mediumImpact();
    final record = await state.quickRecord(item);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.recordedForToday(item.name)),
          persist: false,
          action: SnackBarAction(
            label: context.l10n.undo,
            onPressed: () => state.deleteRecord(
              record.id!,
              itemId: record.itemId,
            ),
          ),
        ),
      );
  }

  void _showAlreadyToday(Item item) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.alreadyRecordedToday(item.name)),
          persist: false,
          action: SnackBarAction(
            label: context.l10n.recordAgain,
            onPressed: () => _addToday(item),
          ),
        ),
      );
  }

  Future<void> _openArchived() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ArchivedPage()),
    );
  }

  Future<void> _openReport() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReportPage()),
    );
  }

  Future<void> _openData() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DataTransferPage()),
    );
  }

  Future<void> _openLanguage() async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _LanguageDialog(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.state,
    required this.onArchived,
    required this.onReport,
    required this.onData,
    required this.onLanguage,
    required this.onCreate,
  });

  final AppState state;
  final VoidCallback onArchived;
  final VoidCallback onReport;
  final VoidCallback onData;
  final VoidCallback onLanguage;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = todayOnly();
    final total = state.activeItems.length;
    final recorded = state.activeItems
        .where((item) => state.statsFor(item).count > 0)
        .length;
    final summary = total == 0
        ? l10n.homeTagline
        : l10n.homeProgress(recorded, total);
    final subtitle = '${l10n.monthDayWeekday(today, today)} · $summary';

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: const TextStyle(
                            fontSize: 31,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                            height: 1.1,
                          ),
                        ),
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: 5, bottom: 8),
                          decoration: const BoxDecoration(
                            color: AppColors.clay,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.inkSoft,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderMenu(
                archivedCount: state.archivedItems.length,
                locale: state.locale,
                onReport: onReport,
                onData: onData,
                onLanguage: onLanguage,
                onArchived: onArchived,
              ),
              const SizedBox(width: 8),
              _HeaderAction(
                icon: Icons.add_rounded,
                tooltip: l10n.newItem,
                filled: true,
                onTap: onCreate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: filled ? AppColors.ink : AppColors.card,
          shape: BoxShape.circle,
          border: filled ? null : Border.all(color: AppColors.line),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(
              icon,
              size: 21,
              color: filled ? AppColors.paper : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderMenu extends StatelessWidget {
  const _HeaderMenu({
    required this.archivedCount,
    required this.locale,
    required this.onReport,
    required this.onData,
    required this.onLanguage,
    required this.onArchived,
  });

  final int archivedCount;
  final Locale? locale;
  final VoidCallback onReport;
  final VoidCallback onData;
  final VoidCallback onLanguage;
  final VoidCallback onArchived;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      tooltip: l10n.moreActions,
      offset: const Offset(0, 48),
      color: AppColors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      onSelected: (value) {
        switch (value) {
          case 'report':
            onReport();
          case 'data':
            onData();
          case 'language':
            onLanguage();
          case 'archived':
            onArchived();
        }
      },
      itemBuilder: (context) => [
        _menuEntry(
          value: 'report',
          icon: Icons.insights_rounded,
          title: l10n.yearReview,
          subtitle: l10n.yearReviewMenuBody,
        ),
        _menuEntry(
          value: 'data',
          icon: Icons.shield_outlined,
          title: l10n.dataBackup,
          subtitle: l10n.dataBackupMenuBody,
        ),
        _menuEntry(
          value: 'language',
          icon: Icons.translate_rounded,
          title: l10n.language,
          subtitle: locale == null ? l10n.languageSystem : l10n.languageName,
        ),
        if (archivedCount > 0)
          _menuEntry(
            value: 'archived',
            icon: Icons.inventory_2_outlined,
            title: l10n.archivedItems,
            subtitle: l10n.archivedItemsCount(archivedCount),
          ),
      ],
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.card,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.line),
        ),
        child: const Icon(
          Icons.more_horiz_rounded,
          size: 21,
          color: AppColors.ink,
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuEntry({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.inkSoft),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow({
    required this.sort,
    required this.count,
    required this.onChanged,
  });

  final HomeSort sort;
  final int count;
  final ValueChanged<HomeSort> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
      child: Row(
        children: [
          // 有的语言标签更长，放不下时换行而不是溢出。
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SortChip(
                  label: context.l10n.sortLongest,
                  selected: sort == HomeSort.longest,
                  onTap: () => onChanged(HomeSort.longest),
                ),
                _SortChip(
                  label: context.l10n.sortDueSoon,
                  selected: sort == HomeSort.dueSoon,
                  onTap: () => onChanged(HomeSort.dueSoon),
                ),
                _SortChip(
                  label: context.l10n.sortCategory,
                  selected: sort == HomeSort.category,
                  onTap: () => onChanged(HomeSort.category),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            context.l10n.itemsCount(count),
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: selected ? null : Border.all(color: AppColors.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.paper : AppColors.inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onTemplates, required this.onCreate});

  final VoidCallback onTemplates;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 148,
            height: 132,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 118,
                  height: 118,
                  decoration: const BoxDecoration(
                    color: AppColors.claySoft,
                    shape: BoxShape.circle,
                  ),
                ),
                Positioned(
                  left: 6,
                  top: 12,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.sageSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 14,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.amberSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const Text('🗓️', style: TextStyle(fontSize: 48, height: 1.2)),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            context.l10n.homeEmptyTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.homeEmptyBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.7,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: 236,
            child: FilledButton.icon(
              onPressed: onTemplates,
              icon: const Icon(Icons.grid_view_rounded, size: 18),
              label: Text(context.l10n.startFromTemplates),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onCreate,
            child: Text(context.l10n.createOwnItem),
          ),
        ],
      ),
    );
  }
}

/// 选择界面语言，选完立即生效并记住。
class _LanguageDialog extends StatelessWidget {
  const _LanguageDialog();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SimpleDialog(
      title: Text(context.l10n.language),
      children: [
        for (final locale in [null, ...AppLocalizations.supportedLocales])
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
            onPressed: () {
              Navigator.of(context).pop();
              state.setLocale(locale);
            },
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    // 每种语言用自己的写法，切错了也找得回来。
                    locale == null
                        ? context.l10n.languageSystem
                        : lookupAppLocalizations(locale).languageName,
                    style: const TextStyle(fontSize: 14.5),
                  ),
                ),
                if (state.locale == locale)
                  const Icon(
                    Icons.check_rounded,
                    size: 19,
                    color: AppColors.clay,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class PresetPickerSheet extends StatefulWidget {
  const PresetPickerSheet({super.key});

  @override
  State<PresetPickerSheet> createState() => _PresetPickerSheetState();
}

class _PresetPickerSheetState extends State<PresetPickerSheet> {
  final Set<int> _selected = {};
  bool _saving = false;

  Future<void> _confirm() async {
    if (_selected.isEmpty || _saving) return;
    setState(() => _saving = true);
    final state = context.read<AppState>();
    final l10n = context.l10n;
    await state.addItems(
      _selected.map((index) => itemPresets[index].toItem(l10n)).toList(),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 38,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.line,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.presetSheetTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(false),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Text(
            context.l10n.presetSheetBody,
            style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 82,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: itemPresets.length,
            itemBuilder: (context, index) {
              final preset = itemPresets[index];
              final selected = _selected.contains(index);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selected.remove(index);
                    } else {
                      _selected.add(index);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: selected
                        ? preset.color.withValues(alpha: 0.08)
                        : AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected ? preset.color : AppColors.line,
                      width: selected ? 1.6 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      EmojiTile(
                        emoji: preset.emoji,
                        color: preset.color,
                        size: 40,
                        emojiSize: 20,
                        radius: 13,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              preset.nameIn(context.l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.presetMeta(
                                preset.expectedDays,
                                categoryLabel(context.l10n, preset.category),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Icon(
                          Icons.check_circle_rounded,
                          size: 19,
                          color: preset.color,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: AppColors.paper,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _selected.isEmpty || _saving ? null : _confirm,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.paper,
                      ),
                    )
                  : Text(
                      _selected.isEmpty
                          ? context.l10n.chooseTemplates
                          : context.l10n.addItemsCount(_selected.length),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
