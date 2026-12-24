import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../providers.dart';
import '../../gazette/domain/models.dart';
import '../../rate_detail/presentation/rate_detail_dialog.dart';
import '../../reports/presentation/share_rates.dart';
import 'rate_card.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.conversionMode = false});

  final bool conversionMode;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  bool _filtersOpen = true;
  bool _filtersChosen = false;

  /// The query already counted in the search history.
  String? _remembered;

  SearchTab get _tab =>
      widget.conversionMode ? SearchTab.conversion : SearchTab.search;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  void _focusChanged() {
    if (!mounted) return;
    if (!_focus.hasFocus) _remember();
    setState(() {});
  }

  void _remember() {
    final text = _query.text.trim();
    if (text == _remembered) return;
    if (ref.read(rateSearchControllerProvider(_tab)).total == 0) return;
    _remembered = text;
    ref.read(searchHistoryProvider.notifier).record(text);
  }

  void _useSuggestion(String text) {
    _query.text = text;
    _closeFilters();
    ref.read(rateSearchControllerProvider(_tab).notifier)
      ..setText(text)
      ..commit();
    _remembered = null;
    _remember();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is only available after the first dependency pass, so the
    // breakpoint is read here rather than in initState.
    if (_filtersChosen) return;
    _filtersChosen = true;
    _filtersOpen = MediaQuery.sizeOf(context).width >= 700;
  }

  void _closeFilters() {
    if (_filtersOpen) setState(() => _filtersOpen = false);
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = rateSearchControllerProvider(_tab);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    ref.watch(searchHistoryProvider);
    final history = ref.read(searchHistoryProvider.notifier);

    ref.listen(provider, (previous, next) {
      if (next.spec.text != _query.text) {
        _query.value = TextEditingValue(
          text: next.spec.text,
          selection: TextSelection.collapsed(offset: next.spec.text.length),
        );
      }
    });

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          _focus.unfocus();
        },
        const SingleActivator(LogicalKeyboardKey.enter): controller.commit,
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final past = _focus.hasFocus
              ? history.matching(
                  state.spec.text,
                  limit: state.spec.text.trim().isEmpty ? 6 : 3,
                )
              : const <String>[];
          final suggested = _focus.hasFocus
              ? state.suggestions.where((value) => !past.contains(value))
              : const <String>[];
          final header = Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.conversionMode)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Brand.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Brand.gold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      'Only published conversion fee rates appear here. '
                      'Use Search rates for other properties and units.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                Row(
                  children: [
                    Expanded(child: _searchField(controller)),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Share these results on WhatsApp (PDF)',
                      icon: const Icon(Icons.share),
                      color: Brand.green,
                      onPressed: state.total == 0 ? null : _shareResults,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _toolbar(theme, state, controller),
                if (past.isNotEmpty || suggested.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  // Keeps the field focused while a suggestion is tapped.
                  TextFieldTapRegion(
                    child: _chipRow([
                      for (final value in past)
                        ActionChip(
                          avatar: const Icon(Icons.history, size: 16),
                          label: Text(value),
                          onPressed: () => _useSuggestion(value),
                        ),
                      for (final value in suggested)
                        ActionChip(
                          label: Text(value),
                          onPressed: () => _useSuggestion(value),
                        ),
                    ]),
                  ),
                ],
                if (_filtersOpen) ...[
                  const SizedBox(height: 8),
                  _filters(theme, state, controller),
                ],
                if (state.clearedUnit case final unit?)
                  Text(
                    'No conversion fees match in ${unit == Unit.sarsahi ? "Sirsai (Sarsahi)" : unit.label}. Showing all units.',
                  ),
                if (state.widened)
                  const Text(
                    'Nothing found within the selected filters. '
                    'Showing matches from all towns.',
                  ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      state.error!,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.62,
                ),
                child: SingleChildScrollView(child: header),
              ),
              const Divider(height: 1),
              Expanded(child: _results(state)),
            ],
          );
        },
      ),
    );
  }

  Widget _searchField(RateSearchController controller) {
    return TextField(
      controller: _query,
      focusNode: _focus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search area, chak, SR 316, page 38, khasra 8/1…',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _query.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _remember();
                  _query.clear();
                  controller.setText('');
                },
              ),
      ),
      onChanged: (text) {
        _remembered = null;
        _closeFilters();
        controller.setText(text);
      },
      onSubmitted: (_) => controller.commit(),
    );
  }

  Future<void> _shareResults() {
    final provider = rateSearchControllerProvider(_tab);
    final rows = ref.read(provider.notifier).allMatches();
    final state = ref.read(provider);
    final spec = state.spec;
    return shareRatesPdf(
      context,
      ref,
      rows,
      filters: [
        if (spec.text.trim().isNotEmpty) 'Search: ${spec.text.trim()}',
        if (state.widened)
          'Nothing matched within the selected filters; all towns are listed.'
        else ...[
          if (spec.town case final value?) 'Town: $value',
          if (spec.circle case final value?) 'Revenue circle: $value',
          if (spec.classification case final value?) 'Classification: $value',
          if (spec.location case final value?) 'Location: $value',
          if (spec.unit case final value?) 'Unit: ${_unitLabel(value)}',
          if (spec.keyword case final value?) 'Property keyword: $value',
        ],
        if (spec.isConversion) 'Conversion fee rates only',
      ],
    );
  }

  Widget _chipRow(List<Widget> chips) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: 6, children: chips),
    );
  }

  Widget _toolbar(
    ThemeData theme,
    SearchViewState state,
    RateSearchController controller,
  ) {
    final spec = state.spec;
    final active = [
      spec.town,
      spec.circle,
      spec.classification,
      spec.location,
      spec.unit,
      spec.keyword,
      if (!widget.conversionMode && spec.conversionOnly) true,
    ].nonNulls.length;
    final count = active == 0 ? '' : ' ($active)';
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  '${Formatters.count(state.total)} '
                  '${state.total == 1 ? 'row' : 'rows'}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (state.loading) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _sortSelector(state, controller),
              IconButton(
                key: const ValueKey('clearFiltersQuick'),
                tooltip: 'Clear filters',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.filter_alt_off, size: 20),
                onPressed: active == 0 ? null : controller.clearFilters,
              ),
              TextButton.icon(
                key: const ValueKey('filtersToggle'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                onPressed: () => setState(() => _filtersOpen = !_filtersOpen),
                icon: Icon(
                  _filtersOpen ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                ),
                label: Text(_filtersOpen ? 'Hide filters' : 'Filters$count'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _unitLabel(Unit unit) =>
      unit == Unit.sarsahi ? 'Sirsai (Sarsahi)' : unit.label;

  Widget _filters(
    ThemeData theme,
    SearchViewState state,
    RateSearchController controller,
  ) {
    final spec = state.spec;
    final facets = state.facets;
    final towns = facets.towns;
    final townValue = towns.contains(spec.town) ? spec.town : null;
    final circleValue = facets.circles.contains(spec.circle)
        ? spec.circle
        : null;
    final classValue = facets.classifications.contains(spec.classification)
        ? spec.classification
        : null;
    final locationValue = facets.locations.contains(spec.location)
        ? spec.location
        : null;
    final unitValue = facets.units.contains(spec.unit) ? spec.unit : null;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _dropdown<String>(
          label: 'Town',
          value: townValue,
          allLabel: 'All towns',
          items: towns,
          onChanged: (value) => controller.setTown(value),
          width: 330,
        ),
        _dropdown<String>(
          label: 'Revenue circle',
          value: circleValue,
          allLabel: 'All circles',
          items: facets.circles,
          onChanged: (value) => controller.setCircle(value),
          width: 260,
        ),
        _dropdown<String>(
          label: 'Classification',
          value: classValue,
          allLabel: 'All classifications',
          items: facets.classifications,
          onChanged: (value) => controller.setClassification(value),
        ),
        _dropdown<String>(
          label: 'Location',
          value: locationValue,
          allLabel: 'All locations',
          items: facets.locations,
          onChanged: (value) => controller.setLocation(value),
        ),
        _dropdown<Unit>(
          label: 'Unit',
          value: unitValue,
          allLabel: 'All units',
          items: facets.units,
          labelOf: _unitLabel,
          onChanged: (value) => controller.setUnit(value),
          width: 200,
        ),
        _dropdown<String>(
          label: 'Property keyword',
          value: spec.keyword,
          allLabel: 'All keywords',
          items: facets.keywords,
          onChanged: (value) => controller.setKeyword(value),
          width: 225,
        ),
        if (!widget.conversionMode &&
            spec.keyword != SearchSpec.conversionKeyword)
          SizedBox(
            height: 48,
            child: FilterChip(
              label: const Text(SearchSpec.conversionKeyword),
              selected: spec.conversionOnly,
              onSelected: (value) => controller.setConversionOnly(value),
            ),
          ),
        OutlinedButton.icon(
          onPressed: controller.clearFilters,
          icon: const Icon(Icons.filter_alt_off, size: 18),
          label: const Text('Clear filters'),
        ),
        OutlinedButton.icon(
          onPressed: controller.reset,
          icon: const Icon(Icons.restart_alt, size: 18),
          label: const Text('Reset'),
        ),
        FilledButton.icon(
          onPressed: _closeFilters,
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Done'),
        ),
      ],
    );
  }

  Widget _sortSelector(SearchViewState state, RateSearchController controller) {
    const labels = {
      SortMode.relevance: 'Relevance',
      SortMode.serialAsc: 'SR number',
      SortMode.rateLow: 'Rate: low to high',
      SortMode.rateHigh: 'Rate: high to low',
    };
    return PopupMenuButton<SortMode>(
      tooltip: 'Sort',
      initialValue: state.spec.sort,
      onSelected: controller.setSort,
      itemBuilder: (context) => [
        for (final entry in labels.entries)
          PopupMenuItem(value: entry.key, child: Text(entry.value)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort, size: 18),
            const SizedBox(width: 4),
            Flexible(child: Text(labels[state.spec.sort]!)),
          ],
        ),
      ),
    );
  }

  Widget _results(SearchViewState state) {
    final theme = Theme.of(context);
    if (state.rows.isEmpty && !state.loading) {
      return ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Icon(Icons.search_off, size: 40, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            ref.watch(ratesProvider).all.isEmpty
                ? 'No Gazette loaded. Import one from Settings and backup.'
                : 'No published row matches these filters.',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            state.spec.isConversion
                ? 'No published conversion fees match this selection. '
                      'Try another town or unit, or clear filters to broaden the search.'
                : 'Try a chak code such as 13/G, an SR number such as 316, or clear a filter.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1080 ? 2 : 1;
        final rows = <Widget>[];
        for (var index = 0; index < state.rows.length; index += columns) {
          final chunk = state.rows.skip(index).take(columns).toList();
          rows.add(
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
                              query: state.spec.text,
                              onOpen: () =>
                                  openRateDetail(context, ref, chunk[i]),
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
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            ...rows,
            if (state.hasMore)
              Center(
                child: FilledButton.tonalIcon(
                  onPressed: () => ref
                      .read(rateSearchControllerProvider(_tab).notifier)
                      .loadMore(),
                  icon: const Icon(Icons.expand_more),
                  label: Text(
                    'Load more '
                    '(${Formatters.count(state.total - state.rows.length)} remaining)',
                  ),
                ),
              )
            else if (state.rows.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'End of ${Formatters.count(state.total)} matching rows.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required String allLabel,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    String Function(T value)? labelOf,
    double width = 210,
  }) {
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<T>(
        key: ValueKey((label, value)),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, isDense: true),
        hint: Text(allLabel, overflow: TextOverflow.ellipsis),
        items: [
          DropdownMenuItem<T>(
            value: null,
            child: Text(allLabel, overflow: TextOverflow.ellipsis),
          ),
          for (final item in items)
            DropdownMenuItem<T>(
              value: item,
              child: Text(
                labelOf?.call(item) ?? '$item',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
