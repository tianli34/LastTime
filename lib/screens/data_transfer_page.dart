import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/data_transfer.dart';
import '../l10n/l10n.dart';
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
    await _copy(text, context.l10n.jsonBackup);
  }

  Future<void> _copyCsv() async {
    final state = context.read<AppState>();
    final l10n = context.l10n;
    final text = DataTransfer.encodeCsv(state.items, state.allRecords, l10n);
    await _copy(text, l10n.csvTable);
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
        ? context.l10n.charactersCount(text.length)
        : '${(text.length / 1024).toStringAsFixed(1)} KB';
    _snack(context.l10n.copied(label, size));
  }

  Future<void> _showManualCopy(String text, String label) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.manualCopyTitle(label)),
        content: SizedBox(
          width: 480,
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.manualCopyBody,
                style: const TextStyle(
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
            child: Text(context.l10n.close),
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
      if (mounted) _snack(context.l10n.clipboardUnreadable);
      return;
    }
    if (!mounted) return;
    if (text.trim().isEmpty) {
      _snack(context.l10n.clipboardEmpty);
      return;
    }
    await _previewImport(text);
  }

  Future<void> _manualImport() async {
    var textValue = '';
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.pasteBackupTitle),
        content: SizedBox(
          width: 460,
          child: TextField(
            minLines: 7,
            maxLines: 10,
            autofocus: true,
            onChanged: (input) => textValue = input,
            decoration: InputDecoration(
              hintText: context.l10n.pasteBackupHint,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(textValue),
            child: Text(context.l10n.next),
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
      _snack(error.messageIn(context.l10n));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.importDetected(bundle.format)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.itemsAndRecords(
                bundle.items.length,
                bundle.records.length,
              ),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.importMergeBody,
              style: const TextStyle(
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
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.importAction),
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
          title: Text(context.l10n.importDone),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.importItemsAdded(outcome.itemsAdded)),
              const SizedBox(height: 4),
              Text(context.l10n.importRecordsAdded(outcome.recordsAdded)),
              if (outcome.recordsSkipped > 0) ...[
                const SizedBox(height: 4),
                Text(
                  context.l10n.importRecordsSkipped(outcome.recordsSkipped),
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.done),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) _snack(context.l10n.importFailed('$error'));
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
      appBar: AppBar(title: Text(context.l10n.dataBackup)),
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
                        context.l10n.backupIntro,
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
              _SectionLabel(context.l10n.exportSection),
              const SizedBox(height: 10),
              _ExportCard(
                badge: 'JSON',
                badgeColor: AppColors.sage,
                title: context.l10n.fullBackup,
                description: context.l10n.fullBackupBody,
                meta: context.l10n.itemsAndRecords(itemCount, recordCount),
                actionLabel: context.l10n.copyJson,
                recommended: true,
                onPressed: hasItems ? _copyJson : null,
              ),
              const SizedBox(height: 10),
              _ExportCard(
                badge: 'CSV',
                badgeColor: AppColors.amber,
                title: context.l10n.tableData,
                description: context.l10n.tableDataBody,
                meta: context.l10n.tableDataMeta,
                actionLabel: context.l10n.copyCsv,
                onPressed: hasRecords ? _copyCsv : null,
              ),
              const SizedBox(height: 26),
              _SectionLabel(context.l10n.importSection),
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.restoreFromClipboard,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                context.l10n.restoreFromClipboardBody,
                                style: const TextStyle(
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
                            label: Text(context.l10n.importFromClipboard),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: _busy ? null : _manualImport,
                            child: Text(context.l10n.pasteManually),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.importNote,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.6,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text(
                context.l10n.backupAdvice,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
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
          // 标题和说明放得下就分列两端，放不下时说明换到下一行。
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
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
                        child: Text(
                          context.l10n.recommended,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.clayDeep,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  meta,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                ),
              ],
            ),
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
