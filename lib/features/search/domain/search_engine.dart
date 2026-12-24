import 'dart:math' as math;

import '../../gazette/domain/models.dart';

/// Parsed query: free tokens plus explicit field syntax.
class ParsedQuery {
  const ParsedQuery({
    required this.tokens,
    required this.serial,
    required this.page,
    required this.square,
    required this.killa,
    required this.khasra,
    required this.remainingText,
  });

  final List<String> tokens;
  final int? serial;
  final int? page;
  final String square;
  final String killa;
  final String khasra;
  final String remainingText;

  bool get isEmpty =>
      tokens.isEmpty &&
      serial == null &&
      page == null &&
      square.isEmpty &&
      killa.isEmpty &&
      khasra.isEmpty;

  static const empty = ParsedQuery(
    tokens: [],
    serial: null,
    page: null,
    square: '',
    killa: '',
    khasra: '',
    remainingText: '',
  );
}

/// Search rules from LLD section 4, implemented as pure Dart so the behaviour
/// is unit-testable without a database or a device.
class SearchEngine {
  SearchEngine(List<RateRecord> rows) : _rows = List.unmodifiable(rows);

  final List<RateRecord> _rows;

  List<RateRecord> get rows => _rows;

  static final RegExp _serialPattern = RegExp(
    r'(?:^|\s)(?:sr|serial|sr\s*no|rate\s*no)\.?\s*[:#]?\s*(\d{1,5})(?=\s|$)',
    caseSensitive: false,
  );
  static final RegExp _hashSerialPattern = RegExp(
    r'(?:^|\s)#\s*(\d{1,5})(?=\s|$)',
    caseSensitive: false,
  );
  static final RegExp _pagePattern = RegExp(
    r'(?:^|\s)(?:page|pg)\.?\s*[:#]?\s*(\d{1,3})(?=\s|$)',
    caseSensitive: false,
  );
  static final RegExp _squarePattern = RegExp(
    r'(?:^|\s)square\.?\s*(?:no\.?)?\s*[:#]?\s*([\d][\d\s/\-;,]*)(?=\s|$)',
    caseSensitive: false,
  );
  static final RegExp _killaPattern = RegExp(
    r'(?:^|\s)killa\.?\s*(?:no\.?)?\s*[:#]?\s*([\d][\d\s/\-;,]*)(?=\s|$)',
    caseSensitive: false,
  );
  static final RegExp _khasraPattern = RegExp(
    r'(?:^|\s)khasra\.?\s*(?:no\.?)?\s*[:#]?\s*([\d][\d\s/\-;,]*)(?=\s|$)',
    caseSensitive: false,
  );

  static const Map<String, String> _aliases = {
    'gijiani': 'gijyani',
    'gajyani': 'gijyani',
    'gajiani': 'gijyani',
    'gijiyani': 'gijyani',
    'muraad': 'murad',
    'sirsai': 'sarsahi',
    'sirsahi': 'sarsahi',
    'sarsai': 'sarsahi',
    'murabba': 'square',
    'mouza': 'circle',
  };

  static final _dashes = RegExp('[\u2013\u2014]');
  static final _punctuation = RegExp(r'[^a-z0-9/\-;,.]+');
  static final _spaces = RegExp(r'\s+');
  static final _aliasPattern = RegExp('\\b(?:${_aliases.keys.join('|')})\\b');
  static final _symbols = RegExp(r'[^a-z0-9]');
  static final _digit = RegExp(r'\d');

  static String normalise(String value) => value
      .toLowerCase()
      .replaceAll(_dashes, '-')
      .replaceAll(_punctuation, ' ')
      .replaceAll(_spaces, ' ')
      .trim()
      .replaceAllMapped(_aliasPattern, (match) => _aliases[match[0]]!);

  static String compact(String value) => value.replaceAll(_symbols, '');

  static ParsedQuery parseQuery(String raw) {
    // The labelled fee phrase is a structured filter, including the old chip wording.
    var working = raw.replaceAll(SearchSpec.conversionPhrase, ' ');
    int? serial;
    int? page;
    var square = '';
    var killa = '';
    var khasra = '';

    String? take(RegExp pattern) {
      final match = pattern.firstMatch(working);
      if (match == null) return null;
      working = working.replaceRange(match.start, match.end, ' ');
      return match.group(1)?.trim();
    }

    final serialText = take(_hashSerialPattern) ?? take(_serialPattern);
    if (serialText != null) serial = int.tryParse(serialText);
    final pageText = take(_pagePattern);
    if (pageText != null) page = int.tryParse(pageText);
    square = take(_squarePattern) ?? '';
    killa = take(_killaPattern) ?? '';
    khasra = take(_khasraPattern) ?? '';

    final tokens = normalise(
      working,
    ).split(' ').where((token) => token.isNotEmpty).toList(growable: false);

    return ParsedQuery(
      tokens: tokens,
      serial: serial,
      page: page,
      square: square.trim(),
      killa: killa.trim(),
      khasra: khasra.trim(),
      remainingText: working.trim(),
    );
  }

  /// Inclusive numeric membership for values such as "13-19", "1; 18-23",
  /// "35, 37" or a single "16". Non-numeric values fall back to exact text.
  static bool valueContains(String cell, String query) {
    final wanted = query.trim();
    if (wanted.isEmpty) return true;
    if (cell.trim().isEmpty) return false;
    final target = normalise(wanted);
    final pieces = cell
        .split(RegExp(r'[;,]'))
        .map((piece) => piece.trim())
        .where((piece) => piece.isNotEmpty);
    for (final piece in pieces) {
      final normal = normalise(piece);
      if (normal == target) return true;
      final range = RegExp(r'^(\d+)\s*-\s*(\d+)$').firstMatch(normal);
      final number = int.tryParse(target);
      if (range != null && number != null) {
        final low = int.tryParse(range.group(1)!);
        final high = int.tryParse(range.group(2)!);
        if (low != null &&
            high != null &&
            number >= math.min(low, high) &&
            number <= math.max(low, high)) {
          return true;
        }
      }
      if (!target.contains(RegExp(r'\d'))) {
        if (normal.contains(target)) return true;
      }
    }
    return false;
  }

  static bool khasraContains(String cell, String query) {
    final wanted = normalise(query);
    if (wanted.isEmpty) return true;
    return cell
        .split(RegExp(r'[;,]'))
        .map((piece) => normalise(piece))
        .any((piece) => piece == wanted);
  }

  // Match whole words in the property description, independent of town names.
  // The patterns cover the other spellings the Gazette prints for a keyword.
  static final _terms = {
    for (final MapEntry(key: term, value: pattern) in const {
      'Abadi': 'Abadi',
      'Agricultural': 'Agricultur(?:al|e)',
      'Both sides': r'both\s+sides?|dono\s+itraf',
      'Canal': 'Canal',
      'Chowk': 'Chowk',
      'Civil Hospital': 'Civil Hospital',
      'Colony': 'Colony',
      'Constructed':
          r'construc\s?ted|constracted|constrsuted|constrated|construction',
      'Garden': 'Garden',
      'House': 'Houses?',
      'Housing': 'Housing',
      'Land': 'Land',
      'Link Road': 'Link Road',
      'Main Road': 'Main Road',
      'Mandi': 'Mandi',
      'Market': 'Market',
      'MC Limit': 'MC Limit',
      'Municipal Limit': r'Municipal\s+(?:Committee\s+)?Limit',
      'Plot': 'Plots?|Polt',
      'Railway': 'Railway',
      'Road': 'Road',
      'Scheme': 'Scheme',
      'Shop': 'Shops?',
      'Vacant': 'Vacant|Vacnat',
    }.entries)
      // "eme" is left over where the Gazette wraps "Scheme" onto the next word.
      term: RegExp('\\b(?:eme)?(?:$pattern)\\b', caseSensitive: false),
  };

  // Extra words a row answers to when typed, on top of what is printed.
  static final _spellings = {
    'both sides dono itraf': RegExp(r'\b(?:both sides?|dono itraf)\b'),
    'constructed': RegExp('construc ted|constracted|constrsuted|constrated'),
    'vacant': RegExp('vacnat'),
    'plot': RegExp(r'\bpolt\b'),
    'fordwah fw': RegExp(r'\bf\.w\.'),
  };

  // Text work is done once per row, so that typing stays responsive.
  final _indexed = <RateRecord, _Indexed>{};
  final _normals = <String, String>{};
  final _circleLabels = <String, String>{};
  final _close = <String, Set<String>>{};

  late final _vocabulary = {for (final row in _rows) ..._index(row).words};

  /// Indexes every row up front, so the first letter typed is not delayed.
  void prepare() => _vocabulary;

  String _normal(String value) =>
      _normals.putIfAbsent(value, () => normalise(value));

  String _circle(String value) =>
      _circleLabels.putIfAbsent(value, () => circleLabel(value));

  _Indexed _index(RateRecord row) => _indexed.putIfAbsent(row, () {
    final haystack = [
      row.searchText,
      for (final MapEntry(:key, :value) in _spellings.entries)
        if (value.hasMatch(row.searchText)) key,
    ].join(' ');
    final spaced = haystack.replaceAll(_symbols, ' ');
    return _Indexed(
      haystack: haystack,
      glued: compact(haystack),
      spaced: ' $spaced',
      area: normalise('${row.revenueCircle} ${row.propertyArea}'),
      words: {
        for (final word in spaced.split(' '))
          if (word.length > 2 && !word.contains(_digit)) word,
      },
    );
  });

  bool _contains(_Indexed entry, String token) {
    // One or two letters only count at the start of a word.
    if (token.length < 3 && !token.contains(_digit)) {
      return entry.spaced.contains(' $token');
    }
    return entry.haystack.contains(token) ||
        entry.glued.contains(compact(token));
  }

  /// Words accepted in place of [token] when no row contains it as typed.
  Set<String> _closeWords(String token) => _close.putIfAbsent(token, () {
    if (token.length < 4 || token.contains(_digit)) return const {};
    if (_rows.any((row) => _contains(_index(row), token))) return const {};
    final allowed = token.length < 7 ? 1 : 2;
    return {
      for (final word in _vocabulary)
        if (word[0] == token[0] && _prefixDistance(token, word) <= allowed)
          word,
    };
  });

  /// Edits, including swapped letters, that turn [typed] into a start of
  /// [word].
  static int _prefixDistance(String typed, String word) {
    final width = math.min(word.length, typed.length + 2);
    var before = List<int>.filled(width + 1, 0);
    var previous = List<int>.generate(width + 1, (index) => index);
    for (var i = 1; i <= typed.length; i++) {
      final current = List<int>.filled(width + 1, i);
      for (var j = 1; j <= width; j++) {
        final cost = typed[i - 1] == word[j - 1] ? 0 : 1;
        var best = math.min(previous[j] + 1, current[j - 1] + 1);
        best = math.min(best, previous[j - 1] + cost);
        if (i > 1 &&
            j > 1 &&
            typed[i - 1] == word[j - 2] &&
            typed[i - 2] == word[j - 1]) {
          best = math.min(best, before[j - 2] + 1);
        }
        current[j] = best;
      }
      before = previous;
      previous = current;
    }
    return previous.reduce(math.min);
  }

  late final keywords = _availableTerms(false);
  late final conversionKeywords = _availableTerms(true);

  List<String> _availableTerms(bool conversion) {
    final rows = conversion ? _rows.where((row) => row.conversionTag) : _rows;
    return [
      if (rows.any((row) => row.conversionTag)) SearchSpec.conversionKeyword,
      for (final term in _terms.entries)
        if (rows.any((row) => term.value.hasMatch(row.propertyArea))) term.key,
    ];
  }

  static final _circleNumber = RegExp(r'\bNo\s*\.\s*(?=\d)');
  static final _circleSlash = RegExp(r'(\d)\s*/\s*(?=[A-Za-z])');
  static final _circleCanal = RegExp(r'\b(?:Gijiani|Gajyani|Gajiani)\b');

  /// One name per revenue circle, however the Gazette spelt it on that row.
  static String circleLabel(String value) => value
      .replaceAll(_circleNumber, 'No. ')
      .replaceAllMapped(_circleSlash, (match) => '${match[1]} ')
      .replaceAll(_circleCanal, 'Gijyani')
      .replaceAll(RegExp(r'\bMurad\b'), 'Muraad')
      .replaceAll('F.W.', 'Fordwah');

  bool _matchesFilters(
    RateRecord row,
    SearchSpec spec, {
    bool ignoreTown = false,
  }) {
    if (spec.town != null && !ignoreTown && row.town != spec.town) return false;
    if (spec.circle != null &&
        _circle(row.revenueCircle) != _circle(spec.circle!)) {
      return false;
    }
    if (spec.classification != null &&
        row.classification != spec.classification) {
      return false;
    }
    if (spec.location != null && row.location != spec.location) return false;
    if (spec.unit != null && row.unit != spec.unit) return false;
    if (spec.isConversion && !row.conversionTag) return false;
    if (spec.keyword != null &&
        spec.keyword != SearchSpec.conversionKeyword &&
        _terms[spec.keyword]?.hasMatch(row.propertyArea) != true) {
      return false;
    }
    return true;
  }

  bool _matchesQuery(RateRecord row, ParsedQuery query) {
    if (query.serial != null && row.serial != query.serial) return false;
    if (query.page != null && row.pageNo != query.page) return false;
    if (query.square.isNotEmpty && !valueContains(row.squareNo, query.square)) {
      return false;
    }
    if (query.killa.isNotEmpty && !valueContains(row.killaNo, query.killa)) {
      return false;
    }
    if (query.khasra.isNotEmpty &&
        !khasraContains(row.khasraNo, query.khasra)) {
      return false;
    }

    if (query.tokens.isEmpty) return true;
    final entry = _index(row);
    for (final token in query.tokens) {
      if (_contains(entry, token)) continue;
      if (entry.words.any(_closeWords(token).contains)) continue;
      return false;
    }
    return true;
  }

  double _score(RateRecord row, ParsedQuery query) {
    var score = 0.0;
    if (query.serial != null && row.serial == query.serial) score += 1000;
    if (query.tokens.isEmpty) return score - row.propertyArea.length / 1000;
    final area = _index(row).area;
    for (final token in query.tokens) {
      if (area.startsWith(token)) {
        score += 3;
      } else if (area.contains(' $token')) {
        score += 4;
      } else if (area.contains(token)) {
        score += 2;
      } else if (row.searchText.contains(token)) {
        score += 1;
      }
    }
    // Prefer shorter, more specific descriptions when relevance is otherwise equal.
    score -= row.propertyArea.length / 1000;
    return score;
  }

  List<RateRecord> _filtered(SearchSpec spec, {bool ignoreTown = false}) {
    final query = parseQuery(spec.text);
    final result = <RateRecord>[];
    for (final row in _rows) {
      if (!_matchesFilters(row, spec, ignoreTown: ignoreTown)) continue;
      if (!_matchesQuery(row, query)) continue;
      result.add(row);
    }
    return result;
  }

  SearchResult search(
    SearchSpec spec, {
    required int offset,
    required int limit,
  }) {
    final query = parseQuery(spec.text);
    final matches = _filtered(spec);

    switch (spec.sort) {
      case SortMode.relevance:
        final scores = Map<RateRecord, double>.identity();
        for (final row in matches) {
          scores[row] = _score(row, query);
        }
        matches.sort((a, b) {
          final byScore = scores[b]!.compareTo(scores[a]!);
          if (byScore != 0) return byScore;
          return a.serial.compareTo(b.serial);
        });
      case SortMode.serialAsc:
        matches.sort((a, b) => a.serial.compareTo(b.serial));
      case SortMode.rateLow:
        matches.sort((a, b) {
          final byRate = a.dcRatePkr.compareTo(b.dcRatePkr);
          return byRate != 0 ? byRate : a.serial.compareTo(b.serial);
        });
      case SortMode.rateHigh:
        matches.sort((a, b) {
          final byRate = b.dcRatePkr.compareTo(a.dcRatePkr);
          return byRate != 0 ? byRate : a.serial.compareTo(b.serial);
        });
    }

    final start = offset.clamp(0, matches.length);
    final end = (start + limit).clamp(0, matches.length);
    return SearchResult(
      rows: matches.sublist(start, end),
      total: matches.length,
      offset: start,
      limit: limit,
    );
  }

  FacetOptions facets(SearchSpec spec) {
    final query = parseQuery(spec.text);
    final towns = <String>{};
    final circles = <String>{};
    final classifications = <String>{};
    final locations = <String>{};
    final units = <Unit>{};
    final counts = <String, int>{};

    for (final row in _rows) {
      if (!_matchesQuery(row, query)) continue;
      if (!_matchesFilters(row, spec, ignoreTown: true)) continue;
      towns.add(row.town);
    }
    for (final row in _rows) {
      if (!_matchesQuery(row, query)) continue;
      if (!_matchesFilters(row, spec)) continue;
      final circle = _circle(row.revenueCircle);
      circles.add(circle);
      classifications.add(row.classification);
      locations.add(row.location);
      units.add(row.unit);
      final townKey = 'town:${row.town}';
      counts[townKey] = (counts[townKey] ?? 0) + 1;
      final circleKey = 'circle:$circle';
      counts[circleKey] = (counts[circleKey] ?? 0) + 1;
      final classKey = 'classification:${row.classification}';
      counts[classKey] = (counts[classKey] ?? 0) + 1;
      final locationKey = 'location:${row.location}';
      counts[locationKey] = (counts[locationKey] ?? 0) + 1;
      final unitKey = 'unit:${row.unit.label}';
      counts[unitKey] = (counts[unitKey] ?? 0) + 1;
    }

    final sortedTowns = towns.toList()..sort();
    final sortedCircles = circles.toList()..sort();
    final sortedClasses = classifications.toList()..sort();
    final sortedLocations = locations.toList()..sort();
    final sortedUnits = units.toList()
      ..sort((a, b) => a.label.compareTo(b.label));

    return FacetOptions(
      towns: sortedTowns,
      circles: sortedCircles,
      classifications: sortedClasses,
      locations: sortedLocations,
      units: sortedUnits,
      counts: counts,
    );
  }

  List<String> suggestions(SearchSpec spec, {int limit = 5}) {
    final query = parseQuery(spec.text);
    if (query.tokens.isEmpty && query.serial == null) return const [];
    final prefix = normalise(spec.text);
    final candidates = <String, int>{};

    void add(String value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      final normal = _normal(trimmed);
      if (normal.length < 2) return;
      if (normal == prefix) return;
      if (!normal.contains(prefix.split(' ').first)) return;
      candidates[trimmed] = (candidates[trimmed] ?? 0) + 1;
    }

    for (final row in _filtered(spec)) {
      add(row.propertyArea);
      add(row.revenueCircle);
      add(row.classification);
      add(row.location);
      if (row.chakCode.isNotEmpty) add(row.chakCode);
    }

    final ranked = candidates.keys.toList()
      ..sort((a, b) {
        final na = _normal(a);
        final nb = _normal(b);
        final pa = na.startsWith(prefix) ? 0 : 1;
        final pb = nb.startsWith(prefix) ? 0 : 1;
        if (pa != pb) return pa.compareTo(pb);
        if (candidates[a] != candidates[b]) {
          return (candidates[b] ?? 0).compareTo(candidates[a] ?? 0);
        }
        if (na.length != nb.length) return na.length.compareTo(nb.length);
        return na.compareTo(nb);
      });
    return ranked.take(limit).toList(growable: false);
  }

  List<RateRecord> related(RateRecord rate) {
    final town = normalise(rate.town);
    final circle = normalise(rate.revenueCircle);
    final property = normalise(rate.propertyArea);
    final classification = normalise(rate.classification);
    final location = normalise(rate.location);
    final square = normalise(rate.squareNo);
    final killa = normalise(rate.killaNo);
    final khasra = normalise(rate.khasraNo);

    return _rows
        .where(
          (row) =>
              row.documentId == rate.documentId &&
              row.serial != rate.serial &&
              normalise(row.town) == town &&
              normalise(row.revenueCircle) == circle &&
              normalise(row.propertyArea) == property &&
              normalise(row.classification) == classification &&
              normalise(row.location) == location &&
              normalise(row.squareNo) == square &&
              normalise(row.killaNo) == killa &&
              normalise(row.khasraNo) == khasra,
        )
        .toList(growable: false);
  }

  /// Distinct rupees per unit, for the "incomparable units" warning.
  Set<Unit> unitsIn(List<RateRecord> rows) =>
      rows.map((row) => row.unit).toSet();
}

class _Indexed {
  const _Indexed({
    required this.haystack,
    required this.glued,
    required this.spaced,
    required this.area,
    required this.words,
  });

  final String haystack;
  final String glued;
  final String spaced;
  final String area;
  final Set<String> words;
}

/// Highlights literal tokens for display without ever rendering markup.
class Highlighter {
  static List<(String, bool)> segments(String text, String query) {
    final tokens = SearchEngine.parseQuery(
      query,
    ).tokens.where((token) => token.length > 1).toList();
    if (tokens.isEmpty) return [(text, false)];
    final lower = text.toLowerCase();
    final hits = <int, int>{};
    for (final token in tokens) {
      var index = lower.indexOf(token);
      while (index >= 0) {
        hits.putIfAbsent(index, () => index + token.length);
        index = lower.indexOf(token, index + token.length);
      }
    }
    if (hits.isEmpty) return [(text, false)];
    final starts = hits.keys.toList()..sort();
    final output = <(String, bool)>[];
    var cursor = 0;
    for (final start in starts) {
      if (start < cursor) continue;
      if (start > cursor) output.add((text.substring(cursor, start), false));
      output.add((text.substring(start, hits[start]!), true));
      cursor = hits[start]!;
    }
    if (cursor < text.length) output.add((text.substring(cursor), false));
    return output;
  }
}
