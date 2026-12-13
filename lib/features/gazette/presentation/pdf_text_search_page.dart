import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories.dart';
import '../../../providers.dart';
import 'source_page_dialog.dart';

class PdfTextSearchPage extends ConsumerStatefulWidget {
  const PdfTextSearchPage({super.key});

  @override
  ConsumerState<PdfTextSearchPage> createState() => _PdfTextSearchPageState();
}

class _PdfTextSearchPageState extends ConsumerState<PdfTextSearchPage> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<PageHit> _hits = const [];
  bool _searched = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      setState(() {
        _hits = ref.read(pagesProvider).search(text);
        _searched = text.trim().isNotEmpty;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = ref.watch(ratesProvider).activeDocument;
    final pageCount = ref.watch(pagesProvider).pages.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _query,
                onChanged: _search,
                decoration: const InputDecoration(
                  hintText: 'Search the full Gazette text (all 253 pages)',
                  prefixIcon: Icon(Icons.find_in_page_outlined),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                active == null
                    ? 'No rate Gazette is active.'
                    : '${active.filename} · $pageCount pages indexed · '
                          'text search is separate from rate search',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (_searched)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${Formatters.count(_hits.length)} matching '
              '${_hits.length == 1 ? 'page' : 'pages'}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(height: 8),
        const Divider(height: 1),
        Expanded(
          child: !_searched
              ? _hints(theme)
              : _hits.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'No page contains every word in this query.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _hits.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final hit = _hits[index];
                    return Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        title: Text(
                          'Page ${hit.pageNo}',
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            hit.snippet,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            TextButton(
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (_) => SourcePageDialog(
                                  pageNo: hit.pageNo,
                                  initialTab: 1,
                                  caption: 'Extracted text',
                                ),
                              ),
                              child: const Text('Text'),
                            ),
                            TextButton(
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (_) => SourcePageDialog(
                                  pageNo: hit.pageNo,
                                  caption: 'Original page',
                                ),
                              ),
                              child: const Text('Original'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _hints(ThemeData theme) {
    final examples = [
      'conversion fee',
      'Chak No. 13 Gijyani',
      '359,375',
      'Municipal Committee Chishtian',
    ];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Search the printed Gazette itself',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'This searches the extracted text of every page, including rows that are '
          'not part of the 2,334 rate rows. It never changes the source of a rate.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final example in examples)
              ActionChip(
                label: Text(example),
                onPressed: () {
                  _query.text = example;
                  _search(example);
                },
              ),
          ],
        ),
      ],
    );
  }
}
