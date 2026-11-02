import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/presets.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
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
  late String _emoji;
  late Color _color;
  late String _category;
  late bool _showStatus;
  bool _saving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _expectedController = TextEditingController(
      text: item?.expectedDays?.toString() ?? '',
    );
    _expectedController.addListener(_onExpectedChanged);
    _emoji = item?.emoji ?? emojiChoices.first;
    _color = item == null ? AppColors.itemPalette.first : Color(item.colorValue);
    _category = item?.category ?? itemCategories.first;
    _showStatus = item?.showStatus ?? true;
  }

  @override
  void dispose() {
    _expectedController.removeListener(_onExpectedChanged);
    _nameController.dispose();
    _expectedController.dispose();
    super.dispose();
  }

  void _onExpectedChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _toast('给这件事起个名字吧');
      return;
    }
    final expectedText = _expectedController.text.trim();
    int? expectedDays;
    if (expectedText.isNotEmpty) {
      final parsed = int.tryParse(expectedText);
      if (parsed == null || parsed < 1 || parsed > 3650) {
        _toast('期望间隔请填 1–3650 之间的整数');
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
        title: const Text('删除这件事？'),
        content: Text('「${item.name}」和它的全部记录都会被删除，无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.ember),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.deleteItem(item);
    if (!mounted) return;
    Navigator.of(context).pop('deleted');
  }

  Future<void> _addCategory() async {
    final controller = TextEditingController(text: _category);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('自定义分类'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 8,
          decoration: const InputDecoration(hintText: '例如：毛孩子'),
          onSubmitted: (value) =>
              Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    setState(() => _category = result);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      ...itemCategories,
      if (!itemCategories.contains(_category)) _category,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑事项' : '新建事项'),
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
                  child: Text(widget.item!.archived ? '恢复事项' : '归档事项'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('删除事项', style: TextStyle(color: AppColors.ember)),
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
                      autofocus: !_isEditing,
                      textInputAction: TextInputAction.done,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        hintText: '这件事叫什么？比如「理发」',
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
                    _Label(text: '图标'),
                    const SizedBox(height: 10),
                    _EmojiPicker(
                      selected: _emoji,
                      color: _color,
                      onSelected: (emoji) => setState(() => _emoji = emoji),
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 16),
                    _Label(text: '颜色'),
                    const SizedBox(height: 12),
                    _ColorPicker(
                      selected: _color,
                      onSelected: (color) => setState(() => _color = color),
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 16),
                    _Label(text: '分类'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in categories)
                          _ChoiceChip(
                            label: category,
                            selected: _category == category,
                            onTap: () => setState(() => _category = category),
                          ),
                        _ChoiceChip(
                          label: '自定义',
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
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '期望间隔',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '用来判断节奏，不是硬性提醒',
                                style: TextStyle(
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
                            decoration: const InputDecoration(
                              hintText: '可选',
                              suffixText: '天',
                              contentPadding: EdgeInsets.symmetric(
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
                            label: '$days 天',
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
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '显示节奏颜色',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '关掉后只记录，不给这件事上色',
                                style: TextStyle(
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
                    label: const Text('删除这件事'),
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
                        : const Text('保存'),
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
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  final String selected;
  final Color color;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final emoji in emojiChoices)
          GestureDetector(
            onTap: () => onSelected(emoji),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: emoji == selected
                    ? color.withValues(alpha: 0.14)
                    : AppColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: emoji == selected
                      ? color.withValues(alpha: 0.55)
                      : AppColors.line.withValues(alpha: 0.6),
                ),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
      ],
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
                  ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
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
