import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../providers.dart';
import '../../gazette/domain/models.dart';
import '../../rate_detail/presentation/rate_detail_dialog.dart';
import '../../search/presentation/rate_card.dart';

enum KeySource { saved, recent }

class KeysPage extends ConsumerStatefulWidget {
  const KeysPage({super.key, required this.source});

  final KeySource source;

  @override
  ConsumerState<KeysPage> createState() => _KeysPageState();
}

class _KeysPageState extends ConsumerState<KeysPage> {
  String? _town;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repository = ref.watch(ratesProvider);
    final saved = ref.watch(favouritesProvider);
    final recents = ref.watch(recentKeysProvider);

    final keys = widget.source == KeySource.saved
        ? (saved.valueOrNull ?? const <RateKey>{})
        : recents;
    final rows = <RateRecord>[for (final key in keys) ?repository.byKey(key)];

    final towns = rows.map((row) => row.town).toSet().toList()..sort();
    final visible = _town == null
        ? rows
        : rows.where((row) => row.town == _town).toList();
    final ordered = widget.source == KeySource.saved
        ? visible
        : visible; // Recents arrive newest first from the repository.

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 560;
        final summary = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.source == KeySource.saved
                  ? '${Formatters.count(rows.length)} saved '
                        '${rows.length == 1 ? 'rate' : 'rates'}'
                  : '${Formatters.count(rows.length)} recently viewed '
                        '(maximum 50)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.source == KeySource.saved
                  ? 'Favourites persist across restarts and are separate from billing history.'
                  : 'Opening a rate records it here; calculated worksheets do not.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
        final selector = towns.length > 1
            ? SizedBox(
                width: narrow ? double.infinity : 240,
                child: DropdownButtonFormField<String>(
                  initialValue: towns.contains(_town) ? _town : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Town',
                    isDense: true,
                  ),
                  hint: const Text('All towns'),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('All towns'),
                    ),
                    for (final town in towns)
                      DropdownMenuItem<String>(
                        value: town,
                        child: Text(town, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) => setState(() => _town = value),
                ),
              )
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * 0.5,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: narrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          summary,
                          if (selector != null) ...[
                            const SizedBox(height: 8),
                            selector,
                          ],
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: summary),
                          if (selector != null) ...[
                            const SizedBox(width: 16),
                            selector,
                          ],
                        ],
                      ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: rows.isEmpty
                  ? _empty(theme)
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 1080 ? 2 : 1;
                        final cards = <Widget>[];
                        for (
                          var index = 0;
                          index < ordered.length;
                          index += columns
                        ) {
                          final chunk = ordered
                              .skip(index)
                              .take(columns)
                              .toList();
                          cards.add(
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < columns; i++) ...[
                                    if (i > 0) const SizedBox(width: 12),
                                    Expanded(
                                      child: i < chunk.length
                                          ? RateCard(
                                              rate: chunk[i],
                                              query: '',
                                              showSource: false,
                                              onOpen: () => openRateDetail(
                                                context,
                                                ref,
                                                chunk[i],
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }
                        return ListView(
                          padding: const EdgeInsets.all(20),
                          children: cards,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _empty(ThemeData theme) {
    final saved = widget.source == KeySource.saved;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              saved ? Icons.star_border : Icons.history,
              size: 42,
              color: Brand.gold,
            ),
            const SizedBox(height: 12),
            Text(
              saved ? 'No saved rates yet' : 'No recently viewed rates yet',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              saved
                  ? 'Use the star on any rate card to keep it here.'
                  : 'Open a rate detail and it will appear here, newest first.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
