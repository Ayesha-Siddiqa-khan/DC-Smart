import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors.dart';
import '../../../core/formatters.dart';
import '../../../core/money.dart';
import '../../../providers.dart';
import '../../gazette/domain/models.dart';
import '../../reports/adapters/report_service.dart';
import '../../reports/domain/report_model.dart';

class BillingHistoryPage extends ConsumerStatefulWidget {
  const BillingHistoryPage({super.key});

  @override
  ConsumerState<BillingHistoryPage> createState() => _BillingHistoryPageState();
}

class _BillingHistoryPageState extends ConsumerState<BillingHistoryPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _matches(BillSnapshot snapshot, String query) {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return true;
    final haystack = [
      snapshot.caseRef,
      snapshot.ruleRef,
      snapshot.rate.propertyArea,
      snapshot.rate.town,
      snapshot.rate.revenueCircle,
      snapshot.rate.classification,
      snapshot.rate.location,
      snapshot.quantityDecimal,
      snapshot.percentDecimal ?? '',
      snapshot.landPaisa.toString(),
      'sr ${snapshot.serial}',
      snapshot.id,
      Formatters.stamp(snapshot.createdAt),
      Formatters.dateOf(snapshot.createdAt),
    ].join(' ').toLowerCase();
    return text.split(RegExp(r'\s+')).every(haystack.contains);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final history = ref.watch(historyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText:
                        'Search reference, date, property, town, SR or amount',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Refresh history',
                onPressed: () => ref.invalidate(historyProvider),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: history.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Text('Billing history could not be loaded: $error'),
            ),
            data: (snapshots) {
              final visible = snapshots
                  .where((s) => _matches(s, _query.text))
                  .toList();
              if (visible.isEmpty) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.receipt_long_outlined, size: 42),
                        const SizedBox(height: 12),
                        Text(
                          snapshots.isEmpty
                              ? 'No worksheets saved yet'
                              : 'No worksheet matches this search',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          snapshots.isEmpty
                              ? 'Saving, exporting, printing or sharing a calculation stores an '
                                    'immutable worksheet here.'
                              : 'Search by reference, SR number, date, town or amount.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: visible.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final snapshot = visible[index];
                  return Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: ListTile(
                      title: Text(
                        '${Formatters.display(snapshot.rate.propertyArea)} · '
                        'Rs ${formatPaisa(BigInt.from(snapshot.landPaisa))}',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${Formatters.stamp(snapshot.createdAt)} · SR ${snapshot.serial} · '
                        'qty ${snapshot.quantityDecimal} ${snapshot.rate.unit.label}'
                        '${snapshot.hasFee ? ' · fee ${formatPaisa(BigInt.from(snapshot.feePaisa!))}' : ''}'
                        '${snapshot.caseRef.isEmpty ? '' : ' · ${snapshot.caseRef}'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => SnapshotDialog(snapshot: snapshot),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class SnapshotDialog extends ConsumerStatefulWidget {
  const SnapshotDialog({super.key, required this.snapshot});
  final BillSnapshot snapshot;

  @override
  ConsumerState<SnapshotDialog> createState() => _SnapshotDialogState();
}

class _SnapshotDialogState extends ConsumerState<SnapshotDialog> {
  static const ReportService _reports = ReportService();
  bool _busy = false;

  ReportModel get _model => ReportModel.fromSnapshot(widget.snapshot);

  Future<void> _guard(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on AppFailure catch (error) {
      _show(error.message);
    } catch (error) {
      _show('Something went wrong. Nothing was changed.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _export({required bool word}) => _guard(() async {
    final artifact = word ? _reports.docx(_model) : await _reports.pdf(_model);
    final path = await _reports.save(artifact);
    _show(path == null ? 'Save cancelled.' : 'Saved: $path');
  });

  Future<void> _print() => _guard(() async {
    final artifact = await _reports.pdf(_model);
    final started = await _reports.printPdf(artifact);
    _show(
      started
          ? 'Print dialog closed. Check the printer for the actual result.'
          : 'No print job was started.',
    );
  });

  Future<void> _copy() => _guard(() async {
    await Clipboard.setData(ClipboardData(text: _model.plainText()));
    _show('Summary copied.');
  });

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this worksheet?'),
        content: const Text(
          'The immutable snapshot will be removed from billing history. '
          'The published source row is not affected. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(billingProvider).delete(widget.snapshot.id);
    ref.invalidate(historyProvider);
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Worksheet deleted from billing history.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snapshot = widget.snapshot;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 760,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saved worksheet',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${Formatters.stamp(snapshot.createdAt)} · '
                          'ID ${snapshot.id}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: SelectableText(
                  _model.plainText(),
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: _busy ? null : _delete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _export(word: true),
                    icon: const Icon(Icons.description_outlined, size: 18),
                    label: const Text('Word'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _export(word: false),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('PDF'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _print,
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text('Print'),
                  ),
                  FilledButton.icon(
                    onPressed: _busy ? null : _copy,
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copy summary'),
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
