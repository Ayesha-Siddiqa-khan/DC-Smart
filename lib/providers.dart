import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'app_bootstrap.dart';
import 'core/app_info.dart';
import 'data/repositories.dart';
import 'features/gazette/domain/models.dart';
import 'features/search/domain/search_engine.dart';

final bootstrapProvider = Provider<Bootstrap>(
  (ref) =>
      throw UnimplementedError('Bootstrap must be provided before runApp.'),
);

final ratesProvider = Provider((ref) => ref.watch(bootstrapProvider).rates);
final billingProvider = Provider((ref) => ref.watch(bootstrapProvider).billing);
final savedRatesProvider = Provider(
  (ref) => ref.watch(bootstrapProvider).saved,
);
final recentsProvider = Provider((ref) => ref.watch(bootstrapProvider).recents);
final pagesProvider = Provider((ref) => ref.watch(bootstrapProvider).pageText);
final databaseProvider = Provider(
  (ref) => ref.watch(bootstrapProvider).database,
);

/// One draft session per launch: repeated exports of the same calculation
/// reuse the snapshot instead of duplicating history.
final sessionIdProvider = Provider<String>((ref) => const Uuid().v4());

/// Filter options for each dependent level, computed left to right so a child
/// never offers a value from another town.
class FacetBundle {
  const FacetBundle({
    required this.towns,
    required this.circles,
    required this.classifications,
    required this.locations,
    required this.units,
    required this.keywords,
    required this.counts,
  });

  final List<String> towns;
  final List<String> circles;
  final List<String> classifications;
  final List<String> locations;
  final List<Unit> units;
  final List<String> keywords;
  final Map<String, int> counts;

  static const empty = FacetBundle(
    towns: [],
    circles: [],
    classifications: [],
    locations: [],
    units: [],
    keywords: [],
    counts: {},
  );
}

class SearchViewState {
  const SearchViewState({
    required this.spec,
    required this.rows,
    required this.total,
    required this.facets,
    required this.suggestions,
    this.loading = false,
    this.error,
    this.clearedUnit,
  });

  final SearchSpec spec;
  final List<RateRecord> rows;
  final int total;
  final FacetBundle facets;
  final List<String> suggestions;
  final bool loading;
  final String? error;
  final Unit? clearedUnit;

  bool get hasMore => rows.length < total;
}

const int kPageSize = 30;

class RateSearchController extends StateNotifier<SearchViewState> {
  RateSearchController(this._repository, {SearchSpec? initial})
    : super(
        SearchViewState(
          spec: initial ?? const SearchSpec(town: kTownMunicipal),
          rows: const [],
          total: 0,
          facets: FacetBundle.empty,
          suggestions: const [],
        ),
      ) {
    _run();
  }

  final RateRepository _repository;
  Timer? _debounce;
  int _generation = 0;
  SearchSpec? _pending;
  bool _wasConversion = false;

  SearchEngine get _engine => _repository.engine;

  void _run() {
    final generation = ++_generation;
    var spec = _pending ?? state.spec;
    _pending = null;
    try {
      final engine = _engine;
      var page = engine.search(spec, offset: 0, limit: kPageSize);
      Unit? clearedUnit;
      // Respect explicit unit choices made after entering conversion mode.
      if (!_wasConversion &&
          spec.isConversion &&
          spec.unit != null &&
          page.total == 0) {
        final broader = spec.copyWith(unit: null);
        final available = engine.search(broader, offset: 0, limit: kPageSize);
        if (available.total > 0) {
          clearedUnit = spec.unit;
          spec = broader;
          page = available;
        }
      }
      _wasConversion = spec.isConversion;
      if (!mounted || generation != _generation) return;
      state = SearchViewState(
        spec: spec,
        rows: page.rows,
        total: page.total,
        clearedUnit: clearedUnit,
        facets: _facetsFor(engine, spec),
        suggestions: engine.suggestions(spec),
      );
    } catch (error) {
      if (!mounted) return;
      state = SearchViewState(
        spec: spec,
        rows: const [],
        total: 0,
        facets: FacetBundle.empty,
        suggestions: const [],
        error: 'Search failed: $error',
      );
    }
  }

  void _schedule() {
    _debounce?.cancel();
    _pending = state.spec;
    state = SearchViewState(
      spec: state.spec,
      rows: state.rows,
      total: state.total,
      facets: state.facets,
      suggestions: state.suggestions,
      loading: true,
    );
    _debounce = Timer(const Duration(milliseconds: 100), _run);
  }

  void setText(String text) {
    _pending = state.spec.copyWith(text: text);
    state = SearchViewState(
      spec: _pending!,
      rows: state.rows,
      total: state.total,
      facets: state.facets,
      suggestions: state.suggestions,
      loading: true,
    );
    _schedule();
  }

  void setTown(String? town) {
    final spec = state.spec.copyWith(
      town: town,
      circle: null,
      classification: null,
      location: null,
      unit: null,
    );
    _apply(spec);
  }

  void setCircle(String? circle) {
    _apply(
      state.spec.copyWith(
        circle: circle == null ? null : SearchEngine.circleLabel(circle),
        classification: null,
        location: null,
        unit: null,
      ),
    );
  }

  void setClassification(String? value) => _apply(
    state.spec.copyWith(classification: value, location: null, unit: null),
  );

  void setLocation(String? value) =>
      _apply(state.spec.copyWith(location: value, unit: null));

  void setUnit(Unit? unit) => _apply(state.spec.copyWith(unit: unit));

  void setSort(SortMode sort) => _apply(state.spec.copyWith(sort: sort));

  void setConversionOnly(bool value) =>
      _apply(state.spec.copyWith(conversionOnly: value));

  void setTab(SearchTab tab) {
    _debounce?.cancel();
    _apply(SearchSpec(tab: tab, town: kTownMunicipal));
  }

  void setKeyword(String? value) => _apply(state.spec.copyWith(keyword: value));

  void clearFilters() => _apply(state.spec.clearFilters());

  void reset() {
    _debounce?.cancel();
    _apply(
      SearchSpec(
        tab: state.spec.tab,
        town: kTownMunicipal,
        conversionOnly: state.spec.tab == SearchTab.conversion,
      ),
    );
  }

  void _apply(SearchSpec spec) {
    _debounce?.cancel();
    _pending = spec;
    state = SearchViewState(
      spec: spec,
      rows: const [],
      total: 0,
      facets: state.facets,
      suggestions: const [],
      loading: true,
    );
    _run();
  }

  void commit() {
    _debounce?.cancel();
    _run();
  }

  void loadMore() {
    if (!state.hasMore || state.loading) return;
    final engine = _engine;
    final page = engine.search(
      state.spec,
      offset: state.rows.length,
      limit: kPageSize,
    );
    state = SearchViewState(
      spec: state.spec,
      rows: [...state.rows, ...page.rows],
      total: page.total,
      facets: state.facets,
      suggestions: state.suggestions,
    );
  }

  FacetBundle _facetsFor(SearchEngine engine, SearchSpec spec) {
    // Browse the Gazette independently of free text and conversion eligibility.
    // An empty result must never hide the active filters or prevent switching.
    final catalogue = engine.facets(const SearchSpec());
    final circles = engine.facets(SearchSpec(town: spec.town));
    final classes = engine.facets(
      SearchSpec(town: spec.town, circle: spec.circle),
    );
    final locations = engine.facets(
      SearchSpec(
        town: spec.town,
        circle: spec.circle,
        classification: spec.classification,
      ),
    );
    return FacetBundle(
      towns: catalogue.towns,
      circles: circles.circles,
      classifications: classes.classifications,
      locations: locations.locations,
      units: catalogue.units,
      keywords: spec.tab == SearchTab.conversion
          ? engine.conversionKeywords
          : engine.keywords,
      counts: engine.facets(spec).counts,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final rateSearchControllerProvider = StateNotifierProvider.autoDispose
    .family<RateSearchController, SearchViewState, SearchTab>((ref, tab) {
      return RateSearchController(
        ref.watch(ratesProvider),
        initial: SearchSpec(
          tab: tab,
          town: kTownMunicipal,
          conversionOnly: tab == SearchTab.conversion,
        ),
      );
    });

/// Theme selection is persisted in the settings table.
class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._ref) : super(ThemeMode.system) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    final stored = await _ref.read(ratesProvider).setting('theme_mode');
    final mode = switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (mounted) state = mode;
  }

  Future<void> select(ThemeMode mode) async {
    state = mode;
    await _ref.read(ratesProvider).setSetting('theme_mode', mode.name);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeController, ThemeMode>(
  (ref) => ThemeController(ref),
);

class FavouritesController extends StateNotifier<AsyncValue<Set<RateKey>>> {
  FavouritesController(this._ref) : super(const AsyncValue.loading()) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    try {
      final keys = await _ref.read(savedRatesProvider).keys();
      if (mounted) state = AsyncValue.data(keys);
    } catch (error, stack) {
      if (mounted) state = AsyncValue.error(error, stack);
    }
  }

  Future<bool> toggle(RateKey key) async {
    final current = state.valueOrNull ?? <RateKey>{};
    final added = await _ref.read(savedRatesProvider).toggle(key);
    final next = {...current};
    if (added) {
      next.add(key);
    } else {
      next.remove(key);
    }
    if (mounted) state = AsyncValue.data(next);
    return added;
  }

  bool contains(RateKey key) => state.valueOrNull?.contains(key) ?? false;

  Future<void> reload() => _load();
}

final favouritesProvider =
    StateNotifierProvider.autoDispose<
      FavouritesController,
      AsyncValue<Set<RateKey>>
    >((ref) => FavouritesController(ref));

class RecentController extends StateNotifier<List<RateKey>> {
  RecentController(this._ref) : super(const []) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    final keys = await _ref.read(recentsProvider).ordered();
    if (mounted) state = keys;
  }

  Future<void> record(RateKey key) async {
    await _ref.read(recentsProvider).record(key);
    await _load();
  }
}

final recentKeysProvider =
    StateNotifierProvider.autoDispose<RecentController, List<RateKey>>(
      (ref) => RecentController(ref),
    );

final historyProvider = FutureProvider.autoDispose<List<BillSnapshot>>(
  (ref) => ref.watch(ratesProvider).history(),
);
