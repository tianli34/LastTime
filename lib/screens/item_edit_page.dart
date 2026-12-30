import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/presets.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../utils/emoji_input.dart';
import '../widgets/app_card.dart';
import '../widgets/emoji_tile.dart';

class ItemEditPage extends StatefulWidget {
  const ItemEditPage({super.key, this.item});

  final Item? item;

  @override
  State<ItemEditPage> createState() => _ItemEditPageState();
}

class _ItemEditPageState extends State<ItemEditPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _expectedController;
  late final FocusNode _nameFocus;
  late String _emoji;
  late Color _color;
  late String _category;
  late bool _showStatus;
  bool _saving = false;

  /// 名称框里那串字是不是上一个图标自动带入的。记住具体内容而不是布尔标记，
  /// 这样用户哪怕只是点进输入框挪一下光标，也不会被当成改过名字。
  String? _nameFromEmoji;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _nameController.addListener(_onNameChanged);
    _expectedController = TextEditingController(
      text: item?.expectedDays?.toString() ?? '',
    );
    _expectedController.addListener(_onExpectedChanged);
    _nameFocus = FocusNode();
    // 新事项默认选中第一个还在候选里的图标；候选被清空时不带图标。
    final candidates = context.read<AppState>().emojiCandidates;
    _emoji = item?.emoji ?? (candidates.isEmpty ? '' : candidates.first);
    _color = item == null
        ? AppColors.itemPalette.first
        : Color(item.colorValue);
    _category = item?.category ?? itemCategories.first;
    _showStatus = item?.showStatus ?? true;
  }

  @override
  void dispose() {
    _expectedController.removeListener(_onExpectedChanged);
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    _expectedController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _onExpectedChanged() {
    if (mounted) setState(() {});
  }

  /// 名称框内容一变就重建，好让清空按钮跟着出现 / 消失。
  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  /// 一键清空名称：顺便把「这是图标自动带入的名字」的记录也清掉，
  /// 这样之后换图标时仍能正常带入默认名称，点完保持光标在框里。
  void _clearName() {
    _nameFromEmoji = null;
    _nameController.clear();
    _nameFocus.requestFocus();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _toast(context.l10n.nameRequired);
      return;
    }
    final expectedText = _expectedController.text.trim();
    int? expectedDays;
    if (expectedText.isNotEmpty) {
      final parsed = int.tryParse(expectedText);
      if (parsed == null || parsed < 1 || parsed > 3650) {
        _toast(context.l10n.expectedDaysInvalid);
        return;
      }
      expectedDays = parsed;
    }

    setState(() => _saving = true);
    final state = context.read<AppState>();
    if (_isEditing) {
      await state.updateItem(
        widget.item!.copyWith(
          name: name,
          emoji: _emoji,
          colorValue: _color.toARGB32(),
          category: _category,
          expectedDays: expectedDays,
          showStatus: _showStatus,
        ),
      );
    } else {
      await state.addItem(
        Item(
          name: name,
          emoji: _emoji,
          colorValue: _color.toARGB32(),
          category: _category,
          expectedDays: expectedDays,
          showStatus: _showStatus,
          createdAt: DateTime.now(),
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop('saved');
  }

  Future<void> _toggleArchived() async {
    final item = widget.item;
    if (item == null) return;
    final archived = !item.archived;
    await context.read<AppState>().setArchived(item, archived);
    if (!mounted) return;
    Navigator.of(context).pop(archived ? 'archived' : 'restored');
  }

  Future<void> _delete() async {
    final item = widget.item;
    if (item == null) return;
    final state = context.read<AppState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteItemTitle),
        content: Text(context.l10n.deleteItemBody(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.ember),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.deleteItem(item);
    if (!mounted) return;
    Navigator.of(context).pop('deleted');
  }

  /// 选中分类：立刻记一次使用，让它下次排在候选列表前面。
  void _chooseCategory(String category) {
    if (category == _category) return;
    setState(() => _category = category);
    unawaited(context.read<AppState>().noteCategoryUsed(category));
  }

  /// 选图标：再点一次已选的图标就取消，事项变成不带图标；
  /// 名称框还空着，或者里面就是上一个图标自动带入的名字时，
  /// 跟着换成这个图标对应的默认事项名称；用户自己写过的名字不动。
  void _chooseEmoji(String emoji) {
    if (emoji == _emoji) {
      _clearEmoji();
      return;
    }
    setState(() {
      _emoji = emoji;
      final suggestion = nameForEmojiSelection(
        context.l10n,
        emoji: emoji,
        currentName: _nameController.text,
        autoFilledName: _nameFromEmoji,
      );
      if (suggestion == null) return;
      _nameController.value = TextEditingValue(
        text: suggestion,
        selection: TextSelection.collapsed(offset: suggestion.length),
      );
      _nameFromEmoji = suggestion.isEmpty ? null : suggestion;
    });
  }

  /// 不要图标：只撤掉图标，名称保持原样，需要的话用名称框右边的 × 清空。
  void _clearEmoji() {
    if (_emoji.isEmpty) return;
    setState(() => _emoji = '');
  }

  /// 添加自定义图标：输入或从快捷候选里挑一个，立刻选中并记住。
  Future<void> _addCustomEmoji() async {
    final emoji = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _CustomEmojiDialog(),
    );
    if (emoji == null || !mounted) return;
    _chooseEmoji(emoji);
    // 即使这次事项最终没保存，图标也会留在候选列表里，下次仍可选。
    await context.read<AppState>().noteEmojiUsed(emoji);
  }

  /// 把移除过的内置图标找回来。
  Future<void> _restoreEmojis() async {
    await context.read<AppState>().restoreHiddenEmojis();
    if (!mounted) return;
    _toast(context.l10n.defaultIconsRestored);
  }

  /// 长按图标可以把它从候选列表里移除，不影响已经保存的事项。
  /// 内置图标移除后能一键找回，自定义图标则是彻底删掉记录。
  Future<void> _removeEmoji(String emoji) async {
    final builtIn = emojiChoices.contains(emoji);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.removeIconTitle),
        content: Text(
          builtIn
              ? context.l10n.removeBuiltInIconBody(emoji)
              : context.l10n.removeCustomIconBody(emoji),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.ember),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AppState>().removeEmoji(emoji);
    if (!mounted) return;
    // 正在编辑的事项原本就用这个图标时，仍把它留在面板上（否则没法取消选中）。
    if (_emoji == emoji && widget.item?.emoji != emoji) {
      setState(() => _emoji = '');
    }
    _toast(context.l10n.iconRemoved(emoji));
  }

  Future<void> _addCategory() async {
    final state = context.read<AppState>();
    // 每次打开都是全新的空输入框，不预填当前分类。
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.customCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: InputDecoration(
            hintText: context.l10n.customCategoryHint,
          ),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted) return;
    if (result == null || result.isEmpty) return;
    // 手输的如果就是某个内置分类，直接选中它，免得多出一个同名分类。
    final category = categoryFromLabel(result);
    setState(() => _category = category);
    // 即使这次事项最终没保存，自定义分类也会被记住，下次仍可选。
    await state.noteCategoryUsed(category);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final categoryCandidates = state.categoryCandidates;
    // 兼容旧数据 / 导入数据里尚未进入候选列表的自定义分类。
    final categories = [
      ...categoryCandidates,
      if (_category.trim().isNotEmpty &&
          !categoryCandidates.contains(_category))
        _category,
    ];
    final emojiCandidates = state.emojiCandidates;
    // 兼容旧版本 / 导入数据里的图标：即使没记进自定义列表，也要能看见、能选中。
    final itemEmoji = widget.item?.emoji;
    final emojiOptions = [
      ...emojiCandidates,
      if (itemEmoji != null &&
          itemEmoji.trim().isNotEmpty &&
          !emojiCandidates.contains(itemEmoji))
        itemEmoji,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? context.l10n.editItem : context.l10n.newItem),
        actions: [
          if (_isEditing)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (value) {
                if (value == 'archive') _toggleArchived();
                if (value == 'delete') _delete();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'archive',
                  child: Text(
                    widget.item!.archived
                        ? context.l10n.restoreItem
                        : context.l10n.archiveItem,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    context.l10n.deleteItem,
                    style: const TextStyle(color: AppColors.ember),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EmojiTile(
                    emoji: _emoji,
                    color: _color,
                    size: 62,
                    emojiSize: 30,
                    radius: 20,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      autofocus: !_isEditing,
                      textInputAction: TextInputAction.done,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        hintText: context.l10n.itemNameHint,
                        suffixIcon: _nameController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: context.l10n.clear,
                                iconSize: 18,
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 36,
                                  height: 36,
                                ),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.muted,
                                ),
                                onPressed: _clearName,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _Label(text: context.l10n.icon)),
                        if (state.hasHiddenEmojis)
                          TextButton(
                            onPressed: _restoreEmojis,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              minimumSize: const Size(0, 30),
                              foregroundColor: AppColors.inkSoft,
                            ),
                            child: Text(
                              context.l10n.restoreDefaultIcons,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _EmojiPicker(
                      candidates: emojiOptions,
                      customEmojis: state.customEmojis.toSet(),
                      selected: _emoji,
                      color: _color,
                      onSelected: _chooseEmoji,
                      onClear: _clearEmoji,
                      onAdd: _addCustomEmoji,
                      onRemove: _removeEmoji,
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 16),
                    _Label(text: context.l10n.color),
                    const SizedBox(height: 12),
                    _ColorPicker(
                      selected: _color,
                      onSelected: (color) => setState(() => _color = color),
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 16),
                    _Label(text: context.l10n.category),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in categories)
                          _ChoiceChip(
                            label: categoryLabel(context.l10n, category),
                            selected: _category == category,
                            onTap: () => _chooseCategory(category),
                          ),
                        _ChoiceChip(
                          label: context.l10n.custom,
                          selected: false,
                          icon: Icons.add_rounded,
                          onTap: _addCategory,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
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
                              Text(
                                context.l10n.expectedInterval,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.expectedIntervalBody,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 108,
                          child: TextField(
                            controller: _expectedController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              hintText: context.l10n.optional,
                              suffixText: context.l10n.daysUnit(
                                int.tryParse(_expectedController.text) ?? 0,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final days in const [7, 14, 30, 90, 180, 365])
                          _ChoiceChip(
                            label: context.l10n.daysCount(days),
                            selected: _expectedController.text == '$days',
                            onTap: () {
                              setState(() {
                                _expectedController.text =
                                    _expectedController.text == '$days'
                                    ? ''
                                    : '$days';
                              });
                            },
                          ),
                      ],
                    ),
                    const Divider(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.showRhythmColor,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.showRhythmColorBody,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _showStatus,
                          onChanged: (value) =>
                              setState(() => _showStatus = value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 26),
                Center(
                  child: TextButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(context.l10n.deleteThisItem),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.ember,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.paper,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.paper,
                            ),
                          )
                        : Text(context.l10n.save),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: AppColors.inkSoft,
      ),
    );
  }
}

class _EmojiPicker extends StatelessWidget {
  const _EmojiPicker({
    required this.candidates,
    required this.customEmojis,
    required this.selected,
    required this.color,
    required this.onSelected,
    required this.onClear,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> candidates;
  final Set<String> customEmojis;
  final String selected;
  final Color color;
  final ValueChanged<String> onSelected;
  final VoidCallback onClear;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    // 自定义图标排在最前，刚添加完就能立刻看见；内置图标保持原有顺序。
    final custom = <String>[];
    final builtIn = <String>[];
    for (final emoji in candidates) {
      (customEmojis.contains(emoji) ? custom : builtIn).add(emoji);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final emoji in [...custom, ...builtIn])
              _tile(context.l10n, emoji),
            _noIconTile(context.l10n),
            Tooltip(
              message: context.l10n.addCustomIcon,
              child: GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.line),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.iconPickerHint,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }

  /// 「不使用图标」：摆在候选末尾，尺寸和选中态都跟 emoji 一致。
  Widget _noIconTile(AppLocalizations l10n) {
    final isSelected = selected.trim().isEmpty;
    return Tooltip(
      message: l10n.noIcon,
      child: GestureDetector(
        onTap: onClear,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.14) : AppColors.paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? color.withValues(alpha: 0.55)
                  : AppColors.line.withValues(alpha: 0.6),
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.block_rounded,
            size: 18,
            color: isSelected ? color : AppColors.muted,
          ),
        ),
      ),
    );
  }

  Widget _tile(AppLocalizations l10n, String emoji) {
    final isSelected = emoji == selected;
    final tile = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isSelected ? color.withValues(alpha: 0.14) : AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? color.withValues(alpha: 0.55)
              : AppColors.line.withValues(alpha: 0.6),
        ),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 20)),
    );
    return GestureDetector(
      onTap: () => onSelected(emoji),
      onLongPress: () => onRemove(emoji),
      child: Tooltip(message: l10n.longPressToRemove, child: tile),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onSelected});

  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 12,
      children: [
        for (final color in AppColors.itemPalette)
          GestureDetector(
            onTap: () => onSelected(color),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: color == selected
                    ? Border.all(color: AppColors.ink, width: 2.5)
                    : null,
              ),
              child: color == selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 14,
                    color: selected ? AppColors.paper : AppColors.inkSoft,
                  ),
                  const SizedBox(width: 3),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.paper : AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 自定义图标输入弹窗：既能用系统 emoji 键盘 / 粘贴，也能直接点快捷候选。
class _CustomEmojiDialog extends StatefulWidget {
  const _CustomEmojiDialog();

  @override
  State<_CustomEmojiDialog> createState() => _CustomEmojiDialogState();
}

class _CustomEmojiDialogState extends State<_CustomEmojiDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final emoji = normalizeCustomEmoji(_controller.text);
    if (emoji == null) {
      setState(() => _error = context.l10n.customIconInvalid);
      return;
    }
    Navigator.of(context).pop(emoji);
  }

  @override
  Widget build(BuildContext context) {
    final preview = normalizeCustomEmoji(_controller.text);
    return AlertDialog(
      title: Text(context.l10n.addCustomIcon),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.customIconBody,
              style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.claySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    preview ?? '❔',
                    style: const TextStyle(fontSize: 26),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    // 同时刷新左侧预览，并清掉上次的错误提示。
                    onChanged: (_) => setState(() => _error = null),
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      hintText: context.l10n.customIconHint,
                      errorText: _error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.customIconSuggestions,
              style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final emoji in customEmojiSuggestions)
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(emoji),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 19)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(context.l10n.add)),
      ],
    );
  }
}
