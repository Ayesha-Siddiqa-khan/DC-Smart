import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../data/seed.dart';
import '../data/gazette_import_service.dart';
import '../data/gazette_table_parser.dart';
import '../data/ocr_service.dart';

/// Interactive review dialog for scanned/image-only PDFs (FR-18 / T27).
/// Runs page-by-page offline OCR with cancellation and progress, lets the user
/// inspect and edit every page's text, and never auto-publishes rates.
class OcrReviewDialog extends StatefulWidget {
  const OcrReviewDialog({
    super.key,
    required this.pdfBytes,
    required this.filename,
    required this.pageCount,
    required this.importService,
  });

  final Uint8List pdfBytes;
  final String filename;
  final int pageCount;
  final GazetteImportService importService;

  @override
  State<OcrReviewDialog> createState() => _OcrReviewDialogState();
}

class _OcrReviewDialogState extends State<OcrReviewDialog> {
  final OcrService _ocr = createOcrService();
  final OcrCancelToken _cancel = OcrCancelToken();
  final List<TextEditingController> _controllers = [];
  List<OcrPageResult> _results = const [];

  bool _running = true;
  String _status = 'Starting offline OCR…';
  String? _error;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _cancel.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _start() async {
    if (!_ocr.isAvailable) {
      setState(() {
        _running = false;
        _error = _ocr.engineLabel;
      });
      return;
    }
    try {
      final results = await _ocr.recognizePdf(
        widget.pdfBytes,
        totalPages: widget.pageCount,
        cancelToken: _cancel,
        onProgress: (progress) {
          if (!mounted) return;
          setState(() {
            _current = progress.pageNo;
            _status = progress.status;
          });
        },
      );
      if (!mounted) return;
      for (final page in results) {
        _controllers.add(TextEditingController(text: page.text));
      }
      setState(() {
        _results = results;
        _running = false;
        _status = _cancel.isCancelled
            ? 'OCR cancelled at page $_current.'
            : 'Recognised ${results.length} page(s) via ${_ocr.engineLabel}. '
                  'Review and correct before validating.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _running = false;
        _error = '$error';
      });
    }
  }

  void _validateAndReturn() {
    final pages = [for (final c in _controllers) c.text];
    final table = const GazetteTableParser().parsePages(pages);
    final payload = jsonEncode({
      'document': {
        'filename': widget.filename,
        'sha256': sha256Hex(widget.pdfBytes),
        'district': table.detectedDistrict,
        'tehsil': table.detectedTehsil,
        'financial_year': table.detectedFinancialYear,
        'page_count': pages.length,
        'byte_length': widget.pdfBytes.length,
        'parser_version': 'dcsmart-ocr-review/1.0',
      },
      'pages': [
        for (var i = 0; i < pages.length; i++)
          {'page_no': i + 1, 'text': pages[i]},
      ],
      'rates': table.rows,
    });
    final preview = widget.importService.validateStructuredJson(
      payload,
      filename: widget.filename,
    );
    Navigator.of(context).pop(preview);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 820,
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
                          'Offline OCR review — ${widget.filename}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Unverified OCR draft. Rates are never published without validation and approval.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () {
                      _cancel.cancel();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (_running) ...[
              LinearProgressIndicator(
                value: widget.pageCount > 0
                    ? _current / widget.pageCount
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(_status, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        _cancel.cancel();
                        setState(() => _status = 'Cancelling…');
                      },
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text('Cancel OCR'),
                    ),
                  ],
                ),
              ),
            ] else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final page = _results[index];
                    final pct = (page.confidence * 100).round();
                    return Card(
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Page ${page.pageNo} · Confidence ~$pct% (${page.engineName})',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _controllers[index],
                              maxLines: 8,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      _cancel.cancel();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _running || _controllers.isEmpty
                        ? null
                        : _validateAndReturn,
                    icon: const Icon(Icons.fact_check_outlined, size: 18),
                    label: const Text('Validate extracted table'),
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
