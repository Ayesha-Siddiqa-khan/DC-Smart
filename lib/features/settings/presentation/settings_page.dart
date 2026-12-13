import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_info.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../data/platform_backup.dart';
import '../../gazette/data/gazette_import_service.dart';
import '../../gazette/presentation/ocr_review_dialog.dart';
import '../../../providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _busy = false;
  String? _status;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await action();
    } on AppBackupException catch (error) {
      await _alert('Backup problem', error.message);
    } catch (error) {
      await _alert('Something went wrong', '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _alert(String title, String message) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _createBackup() => _run(() async {
    final bootstrap = ref.read(bootstrapProvider);
    final stamp = Formatters.fileDateTime(DateTime.now());
    final filename = 'DC-Smart-backup-$stamp.dcbackup';
    final download = await buildBackupDownload(
      database: bootstrap.database,
      supportPath: bootstrap.supportPath,
      filename: filename,
    );
    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save DC Smart backup',
      fileName: filename,
      bytes: download.bytes,
      type: FileType.custom,
      allowedExtensions: const ['dcbackup'],
    );
    if (savedPath == null) {
      setState(
        () =>
            _status = 'Backup cancelled; nothing was written outside the app.',
      );
      return;
    }
    await ref
        .read(ratesProvider)
        .setSetting(
          'last_backup_utc',
          DateTime.now().toUtc().toIso8601String(),
        );
    await ref.read(ratesProvider).setSetting('last_backup_path', savedPath);
    setState(
      () => _status =
          'Backup verified and saved: $savedPath (${download.entryCount} entries).',
    );
  });

  Future<void> _restore() => _run(() async {
    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: 'Select a DC Smart backup',
      type: FileType.custom,
      allowedExtensions: const ['dcbackup', 'zip'],
      withData: true,
    );
    final bytes = picked?.files.single.bytes;
    if (bytes == null) {
      setState(() => _status = 'Restore cancelled.');
      return;
    }
    final inspection = await inspectBackupBytes(bytes);
    if (!inspection.valid) {
      await _alert(
        'This backup cannot be restored',
        inspection.problems.join('\n'),
      );
      return;
    }
    if (!mounted) return;
    final proceed = await _confirm(
      'Restore this backup?',
      '${inspection.summary}\n\n'
          'The current library is backed up before replacement.',
    );
    if (!proceed) return;
    final bootstrap = ref.read(bootstrapProvider);
    final summary = await applyBackupBytes(
      database: bootstrap.database,
      supportPath: bootstrap.supportPath,
      bytes: bytes,
    );
    await _alert('Restore status', summary);
    setState(() => _status = summary);
  });

  Future<void> _exportHistory() => _run(() async {
    final bootstrap = ref.read(bootstrapProvider);
    final stamp = Formatters.fileDateTime(DateTime.now());
    final bytes = await exportHistoryJsonBytes(bootstrap.database);
    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Export billing history (JSON)',
      fileName: 'DC-Smart-history-$stamp.json',
      bytes: bytes,
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (savedPath == null) {
      setState(() => _status = 'History export cancelled.');
      return;
    }
    setState(
      () => _status = 'History exported without source PDFs: $savedPath',
    );
  });

  Future<void> _uploadPdf() => _run(() async {
    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: 'Select a Gazette PDF (text search only)',
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      withData: true,
    );
    final file = picked?.files.single;
    final bytes = file?.bytes;
    if (file == null || bytes == null) {
      setState(() => _status = 'PDF upload cancelled.');
      return;
    }
    final bootstrap = ref.read(bootstrapProvider);
    final service = GazetteImportService(
      bootstrap.database,
      vaultStore: bootstrap.vaultStore,
    );
    final result = await service.registerTextOnlyPdf(
      bytes: bytes,
      filename: file.name,
    );
    if (result.duplicate) {
      setState(
        () => _status =
            'Already stored (${result.filename}, SHA-256 ${result.sha256.substring(0, 12)}). '
            'Existing rate library was not changed.',
      );
      return;
    }
    setState(
      () => _status = result.hasReadableText
          ? 'Registered ${result.filename} (${result.pageCount} pages) for text search only. '
                'Active rates are unchanged.'
          : 'Registered ${result.filename} (${result.pageCount} pages), but no readable text '
                'layer was found. Use "Import Gazette PDF" to run offline OCR review.',
    );
  });

  Future<void> _importStructuredPdf() => _run(() async {
    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: 'Select Gazette PDF for structured import',
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      withData: true,
    );
    final file = picked?.files.single;
    final bytes = file?.bytes;
    if (file == null || bytes == null) {
      setState(() => _status = 'Structured PDF import cancelled.');
      return;
    }
    final bootstrap = ref.read(bootstrapProvider);
    final service = GazetteImportService(
      bootstrap.database,
      vaultStore: bootstrap.vaultStore,
    );
    var preview = await service.previewStructuredPdf(
      bytes: bytes,
      filename: file.name,
    );
    if (!preview.valid &&
        preview.issues.any((issue) => issue.code == 'needs_ocr') &&
        mounted) {
      final runOcr = await _confirm(
        'Scanned PDF detected',
        'No readable text layer was found in ${file.name}.\n\n'
            'Run offline OCR to extract pages for manual review and validation? '
            'Nothing is published without your approval.',
      );
      if (!runOcr || !mounted) return;
      final reviewed = await showDialog<StructuredImportPreview>(
        context: context,
        barrierDismissible: false,
        builder: (_) => OcrReviewDialog(
          pdfBytes: bytes,
          filename: file.name,
          pageCount: preview.pageCount,
          importService: service,
        ),
      );
      if (reviewed == null) {
        setState(() => _status = 'OCR review cancelled.');
        return;
      }
      preview = reviewed;
    }
    await _reviewAndPublish(service, preview);
  });

  Future<void> _importStructured() => _run(() async {
    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: 'Select structured Gazette package (.json)',
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );
    final file = picked?.files.single;
    final bytes = file?.bytes;
    if (file == null || bytes == null) {
      setState(() => _status = 'Gazette import cancelled.');
      return;
    }
    final bootstrap = ref.read(bootstrapProvider);
    final service = GazetteImportService(
      bootstrap.database,
      vaultStore: bootstrap.vaultStore,
    );
    final raw = utf8.decode(bytes);
    final preview = service.validateStructuredJson(raw, filename: file.name);
    await _reviewAndPublish(service, preview);
  });

  Future<void> _reviewAndPublish(
    GazetteImportService service,
    StructuredImportPreview preview,
  ) async {
    if (!mounted) return;
    final issuesPreview = preview.issues
        .take(8)
        .map((i) => '• [${i.severity}] ${i.message}')
        .join('\n');
    final more = preview.issues.length > 8
        ? '\n… and ${preview.issues.length - 8} more issue(s).'
        : '';
    if (!preview.valid) {
      await _alert(
        'Import blocked (${preview.errorCount} error(s))',
        '${preview.filename}\n\n$issuesPreview$more\n\n'
            'Nothing was added to the database.',
      );
      return;
    }
    final approved = await _confirm(
      'Approve Gazette import?',
      '${preview.district} · ${preview.tehsil} · ${preview.financialYear}\n'
          '${preview.rowCount} rows · ${preview.pageCount} pages · '
          '${preview.warningCount} warning(s)\n'
          'SHA-256 ${preview.sha256.substring(0, 12)}…'
          '${preview.issues.isEmpty ? '' : '\n\n$issuesPreview$more'}\n\n'
          'Prior Gazette versions and billing history are preserved.',
    );
    if (!approved) {
      setState(() => _status = 'Gazette import cancelled before publishing.');
      return;
    }
    final published = await service.publishStructuredPreview(preview);
    setState(
      () => _status = published.duplicate
          ? 'This Gazette version is already present (${published.documentId}).'
          : 'Published ${published.documentId} (${published.rowsInserted} rows, '
                '${published.issuesRecorded} logged issue(s)). Previous versions preserved.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mode = ref.watch(themeModeProvider);
    final bootstrap = ref.watch(bootstrapProvider);
    final active = bootstrap.rates.activeDocument;
    final lastBackup = ref.watch(lastBackupProvider).valueOrNull;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Settings', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 20),
        _card(
          theme,
          title: 'Appearance',
          children: [
            Text(
              'Reports are always light for printing, whatever theme you choose.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.settings_suggest_outlined),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (selection) {
                ref.read(themeModeProvider.notifier).select(selection.first);
              },
            ),
          ],
        ),
        _card(
          theme,
          title: 'Active Gazette',
          children: [
            if (active == null)
              const Text('No Gazette version is active.')
            else ...[
              Text(active.filename, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                '${active.district} · ${active.tehsil} · ${active.financialYear} · '
                '${active.pageCount} pages · state ${active.state.name}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              SelectableText(
                'SHA-256 ${active.sha256}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Imported ${active.importedAtUtc} · parser ${active.parserVersion}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '${Formatters.count(bootstrap.rates.all.length)} rate rows · '
              '${Formatters.count(bootstrap.seedPages)} pages · '
              'seed ${bootstrap.seedInserted ? 'loaded this launch' : 'already present'}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : _uploadPdf,
                  icon: const Icon(Icons.upload_file_outlined, size: 18),
                  label: const Text('Upload PDF (text only)'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _importStructuredPdf,
                  icon: const Icon(Icons.table_view_outlined, size: 18),
                  label: const Text('Import Gazette PDF'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _importStructured,
                  icon: const Icon(Icons.library_add_outlined, size: 18),
                  label: const Text('Import Gazette JSON'),
                ),
              ],
            ),
          ],
        ),
        _card(
          theme,
          title: 'Storage',
          children: [
            Text(
              'Private application folder',
              style: theme.textTheme.bodySmall?.copyWith(color: Brand.green),
            ),
            const SizedBox(height: 2),
            SelectableText(
              bootstrap.supportPath,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 8),
            FutureBuilder<int?>(
              future: databaseSizeBytes(bootstrap.supportPath),
              builder: (context, snapshot) => Text(
                'Database size: ${snapshot.data != null ? _bytes(snapshot.data!) : 'Browser IndexedDB'}',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        _card(
          theme,
          title: 'Backup and restore',
          children: [
            Text(
              'A .dcbackup archive contains a verified SQLite snapshot, every source PDF '
              'and a hash manifest. It is plaintext and may contain applicant references.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            Text(
              lastBackup == null
                  ? 'No backup created on this device yet.'
                  : 'Last backup: $lastBackup',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _createBackup,
                  icon: const Icon(Icons.backup_outlined, size: 18),
                  label: const Text('Create backup'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _restore,
                  icon: const Icon(Icons.restore, size: 18),
                  label: const Text('Restore backup'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _exportHistory,
                  icon: const Icon(Icons.data_object, size: 18),
                  label: const Text('Export history JSON'),
                ),
                if (_busy)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
              ],
            ),
            if (_status != null) ...[
              const SizedBox(height: 10),
              Text(_status!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
        _card(
          theme,
          title: 'About',
          children: [
            Text('$kAppName $kBuildLabel', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'English only · UK spelling · dates dd MM yyyy · times hh:mm a · '
              'Asia/Karachi display with UTC storage · PKR grouped with commas.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'No telemetry, no automatic upload and no cloud sync. Calculations are '
              'estimates, not approved bills.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }

  Widget _card(
    ThemeData theme, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  String _bytes(int value) {
    if (value < 1024) return '$value B';
    if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KB';
    return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

final lastBackupProvider = FutureProvider.autoDispose<String?>((ref) async {
  final repository = ref.watch(ratesProvider);
  final stamp = await repository.setting('last_backup_utc');
  final path = await repository.setting('last_backup_path');
  if (stamp == null) return null;
  final parsed = DateTime.tryParse(stamp);
  final human = parsed == null ? stamp : Formatters.stamp(parsed.toLocal());
  return path == null ? human : '$human · $path';
});
