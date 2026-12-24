import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/formatters.dart';
import '../../../providers.dart';
import '../domain/models.dart';

Future<void> showSourcePage(BuildContext context, RateRecord rate) {
  return showDialog<void>(
    context: context,
    builder: (_) => SourcePageDialog(
      pageNo: rate.pageNo,
      caption: 'SR ${rate.serial} · ${rate.unit.label}',
    ),
  );
}

Future<void> showPageViewer(
  BuildContext context,
  int pageNo, {
  String? caption,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => SourcePageDialog(pageNo: pageNo, caption: caption),
  );
}

/// Show the active document's original page and its associated text.
class SourcePageDialog extends ConsumerStatefulWidget {
  const SourcePageDialog({
    super.key,
    required this.pageNo,
    this.caption,
    this.initialTab = 0,
  });

  final int pageNo;
  final String? caption;
  final int initialTab;

  @override
  ConsumerState<SourcePageDialog> createState() => _SourcePageDialogState();
}

class _SourcePageDialogState extends ConsumerState<SourcePageDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, 1),
  );
  late int _pageNo = widget.pageNo;
  late Future<Uint8List> _pageBytes = _load();

  int get _pageCount => ref.read(ratesProvider).activeDocument?.pageCount ?? 1;

  Future<Uint8List> _load() async {
    final app = ref.read(bootstrapProvider);
    final doc = app.rates.activeDocument!;
    final bytes = await app.vaultStore.readPdf(doc.sha256);
    if (bytes == null) throw StateError('Original PDF unavailable');
    return bytes;
  }

  void _goTo(int pageNo) {
    final clamped = pageNo.clamp(1, _pageCount);
    setState(() {
      _pageNo = clamped;
      _pageBytes = _load();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pages = ref.watch(pagesProvider);
    final pageText = pages.pages
        .where((page) => page.pageNo == _pageNo)
        .map((page) => page.pageText)
        .firstOrNull;
    final compact = MediaQuery.sizeOf(context).width < 760;

    return Dialog(
      insetPadding: EdgeInsets.all(compact ? 8 : 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1000,
          maxHeight: MediaQuery.sizeOf(context).height * 0.94,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Original Gazette page',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${widget.caption == null ? '' : '${widget.caption} · '}'
                          'page $_pageNo of $_pageCount',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: _pageNo > 1 ? () => _goTo(_pageNo - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: _pageNo < _pageCount
                        ? () => _goTo(_pageNo + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabs,
              tabs: const [
                Tab(text: 'Original page'),
                Tab(text: 'Extracted text'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [_pageView(theme), _textView(theme, pageText)],
              ),
            ),
            Container(
              width: double.infinity,
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.5,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'If the page preview cannot render on this device, use the extracted '
                'text tab. The original PDF remains the authoritative source.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageView(ThemeData theme) {
    return FutureBuilder<Uint8List>(
      future: _pageBytes,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message(
            theme,
            'This page could not be loaded from the active PDF.',
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return PdfPreview(
          key: ValueKey(_pageNo),
          pages: [_pageNo - 1],
          build: (_) async => snapshot.data!,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          allowPrinting: false,
          allowSharing: false,
          initialPageFormat: PdfPageFormat.a4,
          padding: const EdgeInsets.all(8),
          useActions: false,
        );
      },
    );
  }

  Widget _textView(ThemeData theme, String? text) {
    if (text == null || text.trim().isEmpty) {
      return _message(theme, 'No extracted text is stored for page $_pageNo.');
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SelectableText(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
      ),
    );
  }

  Widget _message(ThemeData theme, String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium,
      ),
    ),
  );
}

/// Small helper reused by the PDF text search page.
String pageExcerpt(String text, {int length = 220}) {
  final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (flat.length <= length) {
    return Formatters.display(flat, empty: 'Empty page');
  }
  return '${flat.substring(0, length)}…';
}
