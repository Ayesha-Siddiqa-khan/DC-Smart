import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors.dart';
import '../../../core/formatters.dart';
import '../../../core/money.dart';
import '../../../core/theme.dart';
import '../../../providers.dart';
import '../../gazette/domain/models.dart';
import '../../gazette/presentation/source_page_dialog.dart';
import '../../reports/adapters/report_service.dart';
import '../../reports/domain/report_model.dart';
import '../../search/presentation/rate_card.dart' show BadgeChip;

Future<void> openRateDetail(
  BuildContext context,
  WidgetRef ref,
  RateRecord rate, {
  bool startCalculator = false,
}) async {
  await ref.read(recentKeysProvider.notifier).record(rate.key);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) =>
        RateDetailDialog(rate: rate, startCalculator: startCalculator),
  );
}

class RateDetailDialog extends ConsumerStatefulWidget {
  const RateDetailDialog({
    super.key,
    required this.rate,
    this.startCalculator = false,
    this.snapshot,
  });

  final RateRecord rate;
  final bool startCalculator;
  final BillSnapshot? snapshot;

  @override
  ConsumerState<RateDetailDialog> createState() => _RateDetailDialogState();
}

class _RateDetailDialogState extends ConsumerState<RateDetailDialog> {
  static const ReportService _reports = ReportService();

  late RateRecord _rate;
  final _quantity = TextEditingController(text: '1');
  final _percent = TextEditingController();
  final _rule = TextEditingController();
  final _caseRef = TextEditingController();
  final _calculatorKey = GlobalKey();

  BigInt? _land;
  BigInt? _fee;
  String? _inputError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _rate = widget.rate;
    _recalculate();
  }

  @override
  void dispose() {
    _quantity.dispose();
    _percent.dispose();
    _rule.dispose();
    _caseRef.dispose();
    super.dispose();
  }

  BillDraft _draft() {
    final quantityText = _quantity.text.trim();
    if (quantityText.isEmpty) {
      throw const DecimalException('Enter a quantity.');
    }
    final scaled = parseDecimal(quantityText);
    if (scaled <= BigInt.zero) {
      throw const DecimalException('The quantity must be greater than zero.');
    }
    final percentText = _percent.text.trim();
    final ruleText = _rule.text.trim();
    final percent = percentText.isEmpty ? null : parsePercent(percentText);
    if (percent != null && ruleText.isEmpty) {
      throw const DecimalException(
        'Add the rule reference for the percentage.',
      );
    }
    final land = landValuePaisa(
      quantityScaled: scaled,
      ratePkr: _rate.dcRatePkr,
    );
    if (percent != null) {
      feePaisa(landPaisa: land, percentScaled: percent);
    }
    return BillDraft(
      rate: _rate,
      quantity: canonicalDecimal(scaled),
      percent: percent == null ? null : canonicalDecimal(percent),
      caseRef: _caseRef.text.trim(),
      ruleRef: ruleText,
    );
  }

  void _recalculate() {
    try {
      final draft = _draft();
      final quantity = parseDecimal(draft.quantity);
      final percent = draft.percent == null
          ? null
          : parseDecimal(draft.percent!);
      final land = landValuePaisa(
        quantityScaled: quantity,
        ratePkr: _rate.dcRatePkr,
      );
      final fee = percent == null
          ? null
          : feePaisa(landPaisa: land, percentScaled: percent);
      setState(() {
        _land = land;
        _fee = fee;
        _inputError = null;
      });
    } on DecimalException catch (error) {
      setState(() {
        _land = null;
        _fee = null;
        _inputError = error.message;
      });
    }
  }

  Future<BillSnapshot> _persist() async {
    final bootstrap = ref.read(bootstrapProvider);
    final active = bootstrap.rates.activeDocument;
    if (active == null) {
      throw const AppFailure(
        FailureKind.sourceMissing,
        'No Gazette version is active, so this calculation cannot be saved.',
      );
    }
    final snapshot = await bootstrap.billing.saveOrReuse(
      _draft(),
      sessionId: ref.read(sessionIdProvider),
      sourceHash: active.sha256,
      sourceFilename: active.filename,
      sourceYear: active.financialYear,
      sourceDistrict: active.district,
    );
    ref.invalidate(historyProvider);
    return snapshot;
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on DecimalException catch (error) {
      _show(error.message, error: true);
    } on AppFailure catch (error) {
      _show(error.message, error: true);
    } catch (error) {
      _show(AppFailure.unknown(error).message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  Future<bool> _confirmDisclosure() async {
    if (_caseRef.text.trim().isEmpty) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share applicant reference?'),
        content: const Text(
          'This report includes the applicant or file reference you entered. '
          'Confirm that the recipient may see it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Share'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _saveWorksheet() => _guard(() async {
    final snapshot = await _persist();
    _show('Saved worksheet ${snapshot.id.substring(0, 8)} to billing history.');
  });

  Future<void> _export({required bool word}) => _guard(() async {
    final snapshot = await _persist();
    final model = ReportModel.fromSnapshot(snapshot);
    final artifact = word ? _reports.docx(model) : await _reports.pdf(model);
    final path = await _reports.save(artifact);
    if (path == null) {
      _show('Save cancelled. The worksheet is still in billing history.');
      return;
    }
    _show('${word ? 'Word' : 'PDF'} saved: $path');
  });

  Future<void> _print_() => _guard(() async {
    final snapshot = await _persist();
    final artifact = await _reports.pdf(ReportModel.fromSnapshot(snapshot));
    final started = await _reports.printPdf(artifact);
    _show(
      started
          ? 'Print dialog closed. Check the printer for the actual result.'
          : 'No print job was started. Save the PDF instead.',
    );
  });

  Future<void> _sharePdf() => _guard(() async {
    if (!await _confirmDisclosure()) return;
    final snapshot = await _persist();
    final model = ReportModel.fromSnapshot(snapshot);
    final artifact = await _reports.pdf(model);
    await _reports.shareFile(artifact, text: 'DC Smart valuation worksheet');
    _show('Share sheet opened for ${artifact.filename}.');
  });

  Future<void> _copySummary() => _guard(() async {
    final snapshot = await _persist();
    final text = ReportModel.fromSnapshot(snapshot).plainText();
    await Clipboard.setData(ClipboardData(text: text));
    _show(
      'Summary copied. Worksheet ${snapshot.id.substring(0, 8)} is in billing history.',
    );
  });

  Future<void> _copyReference() => _guard(() async {
    final text =
        'DC Smart SR${_rate.serial}, page ${_rate.pageNo}, '
        '${_rate.unit.label}, Rs ${_rate.dcRateRaw}, '
        '${_rate.town} ${_rate.revenueCircle}';
    await Clipboard.setData(ClipboardData(text: text));
    _show('Reference copied.');
  });

  Future<void> _whatsApp() => _guard(() async {
    if (!await _confirmDisclosure()) return;
    final snapshot = await _persist();
    final model = ReportModel.fromSnapshot(snapshot);
    final opened = await _reports.openWhatsApp(model.plainText());
    _show(
      opened
          ? 'WhatsApp opened in the browser or app. Sending is still your action.'
          : 'WhatsApp could not be opened. Copy the summary instead.',
    );
  });

  Future<void> _useRelated(RateRecord row) async {
    final changed =
        _quantity.text.trim() != '1' ||
        _percent.text.trim().isNotEmpty ||
        _rule.text.trim().isNotEmpty;
    if (changed) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replace the current row?'),
          content: Text(
            'Unsaved calculator values (quantity, percentage, rule) will be cleared '
            'and SR ${row.serial} will be used at quantity 1.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep current'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Use SR ${row.serial}'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }
    setState(() {
      _rate = row;
      _quantity.text = '1';
      _percent.clear();
      _rule.clear();
    });
    _recalculate();
    _show('Using SR ${row.serial} exactly as published. Quantity reset to 1.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final favourites = ref.watch(favouritesProvider);
    final isFavourite = favourites.valueOrNull?.contains(_rate.key) ?? false;
    final related = ref.watch(ratesProvider).related(_rate);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;

    return Dialog(
      insetPadding: EdgeInsets.all(compact ? 8 : 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1000,
          maxHeight:
              MediaQuery.sizeOf(context).height * (compact ? 0.96 : 0.92),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SR ${_rate.serial} · page ${_rate.pageNo} · ${_rate.unit.label}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.propertyArea(_rate.propertyArea),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_rate.town} · ${_rate.revenueCircle}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isFavourite ? 'Remove saved rate' : 'Save rate',
                    onPressed: () async {
                      await ref
                          .read(favouritesProvider.notifier)
                          .toggle(_rate.key);
                    },
                    icon: Icon(
                      isFavourite ? Icons.star : Icons.star_border,
                      color: isFavourite ? Brand.gold : null,
                    ),
                  ),
                  IconButton(
                    tooltip: 'View original Gazette page',
                    onPressed: () => showSourcePage(context, _rate),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        BadgeChip(_rate.classification),
                        BadgeChip(_rate.location, tone: scheme.secondary),
                        BadgeChip(_rate.unit.label, tone: scheme.tertiary),
                        if (_rate.conversionTag)
                          BadgeChip('Conversion fee', tone: Brand.gold),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle('Published entry'),
                    _field('Tehsil', _rate.tehsil),
                    _field('Town', _rate.town),
                    _field('Revenue circle', _rate.revenueCircle),
                    _field('Property / area', _rate.propertyArea),
                    _field('Classification', _rate.classification),
                    _field('Location', _rate.location),
                    _field('Square no.', _rate.squareDisplay),
                    _field('Killa no.', _rate.killaDisplay),
                    _field('Khasra no.', _rate.khasraDisplay),
                    _field(
                      'DC rate (as printed)',
                      'Rs ${_rate.dcRateRaw}',
                      amount: true,
                    ),
                    _field('Unit', _rate.unit.label),
                    _field(
                      'Structure rate (as printed)',
                      _rate.structureRateRaw.isEmpty
                          ? 'Not listed'
                          : 'Rs ${_rate.structureRateRaw} (not included in totals)',
                      amount: true,
                    ),
                    _field(
                      'Gazette SR / page',
                      'SR ${_rate.serial} · page ${_rate.pageNo}',
                    ),
                    if (_identifierWarning(_rate))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'This row prints multiple identifier values. They are kept '
                          'verbatim; the app does not infer pairs.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    _sectionTitle('Valuation worksheet'),
                    Text(
                      'Land value = quantity × published DC rate. No unit conversion, '
                      'structure charge or default fee is applied.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _calculator(theme, scheme),
                    const Divider(height: 32),
                    _sectionTitle('Source'),
                    _sourceLine(),
                    const SizedBox(height: 20),
                    _sectionTitle('Actions'),
                    const SizedBox(height: 4),
                    _actions(theme, scheme),
                    const SizedBox(height: 20),
                    _sectionTitle(
                      'Related published rows '
                      '(${Formatters.count(related.length)})',
                    ),
                    if (related.isEmpty)
                      Text(
                        'No other row shares all descriptors with this entry.',
                        style: theme.textTheme.bodyMedium,
                      )
                    else
                      ...related
                          .take(8)
                          .map(
                            (row) => Card(
                              elevation: 0,
                              margin: const EdgeInsets.only(top: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: scheme.outlineVariant),
                              ),
                              child: ListTile(
                                title: Text(
                                  'SR ${row.serial} · Rs ${row.dcRateRaw} / ${row.unit.label}',
                                ),
                                subtitle: Text(
                                  'Page ${row.pageNo} · ${row.classification} · ${row.location}',
                                ),
                                trailing: TextButton(
                                  onPressed: () => _useRelated(row),
                                  child: const Text('Use'),
                                ),
                              ),
                            ),
                          ),
                    if (related.length > 8)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${related.length - 8} more related rows share the same descriptors.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _identifierWarning(RateRecord rate) {
    bool multi(String value) =>
        value.contains(';') || value.contains(',') || value.contains('-');
    return multi(rate.squareNo) || multi(rate.killaNo) || multi(rate.khasraNo);
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
  );

  Widget _field(String label, String value, {bool amount = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 210,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not listed' : value,
              textAlign: amount ? TextAlign.right : TextAlign.left,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: amount ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _calculator(ThemeData theme, ColorScheme scheme) {
    return Column(
      key: _calculatorKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: 180,
              child: TextField(
                controller: _quantity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: InputDecoration(
                  labelText: 'Quantity (${_rate.unit.label})',
                  helperText: 'Up to 6 decimals',
                ),
                onChanged: (_) => _recalculate(),
              ),
            ),
            SizedBox(
              width: 180,
              child: TextField(
                controller: _percent,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Verified fee % (optional)',
                  helperText: '0 to 100',
                ),
                onChanged: (_) => _recalculate(),
              ),
            ),
            SizedBox(
              width: 220,
              child: TextField(
                controller: _rule,
                decoration: const InputDecoration(
                  labelText: 'Rule reference',
                  helperText: 'Required if a percentage is entered',
                ),
                onChanged: (_) => _recalculate(),
              ),
            ),
            SizedBox(
              width: 240,
              child: TextField(
                controller: _caseRef,
                decoration: const InputDecoration(
                  labelText: 'Applicant / file reference (optional)',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_inputError != null)
                Text(
                  _inputError!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.error,
                  ),
                )
              else ...[
                Text(
                  'Land value',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  _land == null ? '—' : formatPaisa(_land!),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                if (_fee != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Fee at ${_percent.text.trim()}%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatPaisa(_fee!),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'Estimate only. Not an approved bill or a legal determination.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _sourceLine() {
    final active = ref.watch(ratesProvider).activeDocument;
    final theme = Theme.of(context);
    if (active == null) {
      return Text(
        'No active Gazette version.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(active.filename, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 2),
        Text(
          '${active.district} · ${active.tehsil} · ${active.financialYear} · '
          '${active.pageCount} pages · ${active.state.name}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 2),
        SelectableText(
          'SHA-256 ${active.sha256}',
          style: theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () => showSourcePage(context, _rate),
          icon: const Icon(Icons.open_in_new, size: 18),
          label: Text('Open source page ${_rate.pageNo}'),
        ),
      ],
    );
  }

  Widget _actions(ThemeData theme, ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _saveWorksheet,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Save worksheet'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _export(word: false),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text('Export PDF'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _export(word: true),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Export Word'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _print_,
              icon: const Icon(Icons.print_outlined, size: 18),
              label: const Text('Print'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _sharePdf,
              icon: const Icon(Icons.ios_share, size: 18),
              label: const Text('Share PDF'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _whatsApp,
              icon: const Icon(Icons.chat_outlined, size: 18),
              label: const Text('WhatsApp'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _copySummary,
              icon: const Icon(Icons.content_copy, size: 18),
              label: const Text('Copy summary'),
            ),
            TextButton.icon(
              onPressed: _busy ? null : _copyReference,
              icon: const Icon(Icons.link, size: 18),
              label: const Text('Copy reference'),
            ),
          ],
        ),
        if (_busy) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Text('Working…', style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ],
    );
  }
}
