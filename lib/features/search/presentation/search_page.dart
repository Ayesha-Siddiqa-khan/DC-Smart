import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_info.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../providers.dart';
import '../../gazette/domain/models.dart';
import '../../rate_detail/presentation/rate_detail_dialog.dart';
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

  SearchTab get _tab =>
      widget.conversionMode ? SearchTab.conversion : SearchTab.search;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is only available after the first dependency pass, so the
    // breakpoint is read here rather than in initState.
    if (_filtersChosen) return;
    _filtersChosen = true;
    _filtersOpen = MediaQuery.sizeOf(context).width >= 700;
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
          final header = Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
                LayoutBuilder(
                  builder: (context, constraints) {
                    final field = TextField(
                      controller: _query,
                      focusNode: _focus,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText:
                            'Search area, chak, SR 316, page 38, khasra 8/1…',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _query.clear();
                                  controller.setText('');
                                },
                              ),
                      ),
                      onChanged: controller.setText,
                      onSubmitted: (_) => controller.commit(),
                    );
                    final toggle = OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _filtersOpen = !_filtersOpen),
                      icon: Icon(
                        _filtersOpen ? Icons.filter_alt_off : Icons.filter_alt,
                      ),
                      label: Text(_filtersOpen ? 'Hide filters' : 'Filters'),
                    );
                    if (constraints.maxWidth < 460) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          field,
                          const SizedBox(height: 8),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: toggle,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: field),
                        const SizedBox(width: 12),
                        toggle,
                      ],
                    );
                  },
                ),
                if (state.suggestions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final suggestion in state.suggestions)
                        ActionChip(
                          label: Text(suggestion),
                          onPressed: () {
                            _query.text = suggestion;
                            controller.setText(suggestion);
                          },
                        ),
                    ],
                  ),
                ],
                if (_filtersOpen) ...[
                  const SizedBox(height: 8),
                  _filters(theme, state, controller),
                ],
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${Formatters.count(state.total)} '
                          '${state.total == 1 ? 'row' : 'rows'}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (state.loading) ...[
                          const SizedBox(width: 10),
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ],
                      ],
                    ),
                    _sortSelector(state, controller),
                  ],
                ),
                if (state.clearedUnit case final unit?)
                  Text(
                    'No conversion fees match in ${unit == Unit.sarsahi ? "Sirsai (Sarsahi)" : unit.label}. Showing all units.',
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

  Widget _filters(
    ThemeData theme,
    SearchViewState state,
    RateSearchController controller,
  ) {
    final spec = state.spec;
    final facets = state.facets;
    final towns = facets.towns.isEmpty ? const [kTownMunicipal] : facets.towns;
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
          onChanged: controller.setTown,
          width: 330,
        ),
        _dropdown<String>(
          label: 'Revenue circle',
          value: circleValue,
          allLabel: 'All circles',
          items: facets.circles,
          onChanged: controller.setCircle,
          width: 260,
        ),
        _dropdown<String>(
          label: 'Classification',
          value: classValue,
          allLabel: 'All classifications',
          items: facets.classifications,
          onChanged: controller.setClassification,
        ),
        _dropdown<String>(
          label: 'Location',
          value: locationValue,
          allLabel: 'All locations',
          items: facets.locations,
          onChanged: controller.setLocation,
        ),
        _dropdown<Unit>(
          label: 'Unit',
          value: unitValue,
          allLabel: 'All units',
          items: facets.units,
          labelOf: (unit) =>
              unit == Unit.sarsahi ? 'Sirsai (Sarsahi)' : unit.label,
          onChanged: controller.setUnit,
          width: 200,
        ),
        _dropdown<String>(
          label: 'Property keyword',
          value: spec.keyword,
          allLabel: 'All keywords',
          items: facets.keywords,
          onChanged: controller.setKeyword,
          width: 225,
        ),
        if (!widget.conversionMode &&
            spec.keyword != SearchSpec.conversionKeyword)
          SizedBox(
            height: 48,
            child: FilterChip(
              label: const Text(SearchSpec.conversionKeyword),
              selected: spec.conversionOnly,
              onSelected: controller.setConversionOnly,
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
      ],
    );
  }

  Widget _sortSelector(SearchViewState state, RateSearchController controller) {
    return SizedBox(
      width: 230,
      child: DropdownButtonFormField<SortMode>(
        initialValue: state.spec.sort,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Sort', isDense: true),
        items: const [
          DropdownMenuItem(value: SortMode.relevance, child: Text('Relevance')),
          DropdownMenuItem(value: SortMode.serialAsc, child: Text('SR number')),
          DropdownMenuItem(
            value: SortMode.rateLow,
            child: Text('Rate: low to high'),
          ),
          DropdownMenuItem(
            value: SortMode.rateHigh,
            child: Text('Rate: high to low'),
          ),
        ],
        onChanged: (value) {
          if (value != null) controller.setSort(value);
        },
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
            'No published row matches these filters.',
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
