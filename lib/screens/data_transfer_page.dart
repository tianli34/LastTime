import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/data_transfer.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

class DataTransferPage extends StatefulWidget {
  const DataTransferPage({super.key});

  @override
  State<DataTransferPage> createState() => _DataTransferPageState();
}

class _DataTransferPageState extends State<DataTransferPage> {
  bool _busy = false;

  Future<void> _copyJson() async {
    final state = context.read<AppState>();
    final text = DataTransfer.encodeJson(state.items, state.allRecords);
    await _copy(text, 'JSON 备份');
  }

  Future<void> _copyCsv() async {
    final state = context.read<AppState>();
    final text = DataTransfer.encodeCsv(state.items, state.allRecords);
    await _copy(text, 'CSV 表格');
  }

  Future<void> _copy(String text, String label) async {
    try {
      await Clipboard.setData(
        ClipboardData(text: text),
      ).timeout(const Duration(seconds: 3));
    } catch (_) {
      if (!mounted) return;
      await _showManualCopy(text, label);
      return;
    }
    if (!mounted) return;
    final size = text.length < 1024
        ? '${text.length} 字符'
        : '${(text.length / 1024).toStringAsFixed(1)} KB';
    _snack('$label 已复制 · $size');
  }

  Future<void> _showManualCopy(String text, String label) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$label · 手动复制'),
        content: SizedBox(
          width: 480,
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '自动复制没有成功，请全选下面的内容后手动复制。',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      text,
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.5,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Future<void> _importFromClipboard() async {
    String text;
    try {
      final data = await Clipboard.getData(
        Clipboard.kTextPlain,
      ).timeout(const Duration(seconds: 3));
      text = data?.text ?? '';
    } catch (_) {
      _snack('无法读取剪贴板，请改为手动粘贴');
      return;
    }
    if (text.trim().isEmpty) {
      _snack('剪贴板里没有可导入的文本');
      return;
    }
    if (!mounted) return;
    await _previewImport(text);
  }

  Future<void> _manualImport() async {
    var textValue = '';
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('粘贴备份内容'),
        content: SizedBox(
          width: 460,
          child: TextField(
            minLines: 7,
            maxLines: 10,
            autofocus: true,
            onChanged: (input) => textValue = input,
            decoration: const InputDecoration(
              hintText: '把导出的 JSON 或 CSV 文本粘贴到这里',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(textValue),
            child: const Text('下一步'),
          ),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    await _previewImport(text);
  }

  Future<void> _previewImport(String raw) async {
    ImportBundle bundle;
    try {
      bundle = DataTransfer.parse(raw);
    } on DataTransferException catch (error) {
      _snack(error.message);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('检测到 ${bundle.format} 备份'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${bundle.items.length} 个事项 · ${bundle.records.length} 条记录',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '导入会合并到现有数据：同名同分类的事项会合并，完全相同的记录会自动跳过。',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.6,
                color: AppColors.inkSoft,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('导入'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final state = context.read<AppState>();
    setState(() => _busy = true);
    try {
      final outcome = await state.importBundle(bundle);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('导入完成'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('新增 ${outcome.itemsAdded} 个事项'),
              const SizedBox(height: 4),
              Text('导入 ${outcome.recordsAdded} 条记录'),
              if (outcome.recordsSkipped > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '跳过 ${outcome.recordsSkipped} 条重复或无效记录',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('好'),
            ),
          ],
        ),
      );
    } catch (error) {
      _snack('导入失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final itemCount = state.items.length;
    final recordCount = state.allRecords.length;
    final hasItems = itemCount > 0;
    final hasRecords = recordCount > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('数据备份')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              AppCard(
                color: AppColors.sageSoft,
                showBorder: false,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                      color: AppColors.sage,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '所有数据只保存在这台设备上。导出一份备份，换机时再导入即可。',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.6,
                          color: AppColors.sage.withValues(alpha: 0.95),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionLabel('导出'),
              const SizedBox(height: 10),
              _ExportCard(
                badge: 'JSON',
                badgeColor: AppColors.sage,
                title: '完整备份',
                description: '包含全部事项、记录和照片，适合换机迁移。',
                meta: '$itemCount 个事项 · $recordCount 条记录',
                actionLabel: '复制 JSON',
                recommended: true,
                onPressed: hasItems ? _copyJson : null,
              ),
              const SizedBox(height: 10),
              _ExportCard(
                badge: 'CSV',
                badgeColor: AppColors.amber,
                title: '表格数据',
                description: '每条记录一行，可以用 Excel 或数字表格打开。',
                meta: '不含照片与空事项',
                actionLabel: '复制 CSV',
                onPressed: hasRecords ? _copyCsv : null,
              ),
              const SizedBox(height: 26),
              const _SectionLabel('导入'),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.claySoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.content_paste_go_rounded,
                            size: 20,
                            color: AppColors.clay,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '从剪贴板恢复',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                '支持 JSON 与 CSV，导入后自动合并',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _importFromClipboard,
                            icon: const Icon(Icons.paste_rounded, size: 18),
                            label: const Text('从剪贴板导入'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: _busy ? null : _manualImport,
                            child: const Text('手动粘贴'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '同名同分类的事项会合并；完全相同的记录会跳过，不会重复。导入不会删除现有数据。',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.6,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                '建议定期导出 JSON 备份，存到备忘录、网盘或电脑里。',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

class _ExportCard extends StatelessWidget {
  const _ExportCard({
    required this.badge,
    required this.badgeColor,
    required this.title,
    required this.description,
    required this.meta,
    required this.actionLabel,
    required this.onPressed,
    this.recommended = false,
  });

  final String badge;
  final Color badgeColor;
  final String title;
  final String description;
  final String meta;
  final String actionLabel;
  final VoidCallback? onPressed;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: badgeColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (recommended) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.claySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    '推荐',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.clayDeep,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                meta,
                style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              height: 1.6,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: recommended
                ? FilledButton.icon(
                    onPressed: onPressed,
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: Text(actionLabel),
                  )
                : OutlinedButton.icon(
                    onPressed: onPressed,
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: Text(actionLabel),
                  ),
          ),
        ],
      ),
    );
  }
}
