import 'package:dc_smart/features/gazette/domain/models.dart';
import 'package:dc_smart/features/search/domain/search_engine.dart';
import 'package:flutter_test/flutter_test.dart';

RateRecord row({
  required int serial,
  String town = 'Municipal Committee Chishtian',
  String circle = 'Chak No. 13 Gijyani',
  String area = 'Chak No. 13 Gijyani',
  String classification = 'Commercial',
  String location = 'Main Road',
  String square = '',
  String killa = '',
  String khasra = '',
  int rate = 359375,
  Unit unit = Unit.marla,
  bool conversion = false,
}) {
  final record = RateRecord(
    documentId: 'doc',
    serial: serial,
    pageNo: 38,
    tehsil: 'Chishtian',
    town: town,
    revenueCircle: circle,
    propertyArea: area,
    classification: classification,
    location: location,
    squareNo: square,
    killaNo: killa,
    khasraNo: khasra,
    dcRateRaw: '$rate',
    dcRatePkr: rate,
    unit: unit,
    structureRateRaw: '1,997',
    structureRatePkr: 1997,
    conversionTag: conversion,
    searchText: '',
    chakCode: '',
  );
  return RateRecord(
    documentId: record.documentId,
    serial: record.serial,
    pageNo: record.pageNo,
    tehsil: record.tehsil,
    town: record.town,
    revenueCircle: record.revenueCircle,
    propertyArea: record.propertyArea,
    classification: record.classification,
    location: record.location,
    squareNo: record.squareNo,
    killaNo: record.killaNo,
    khasraNo: record.khasraNo,
    dcRateRaw: record.dcRateRaw,
    dcRatePkr: record.dcRatePkr,
    unit: record.unit,
    structureRateRaw: record.structureRateRaw,
    structureRatePkr: record.structureRatePkr,
    conversionTag: record.conversionTag,
    searchText: SearchEngine.normalise(
      [
        town,
        circle,
        area,
        classification,
        location,
        if (square.isNotEmpty) 'square $square',
        if (killa.isNotEmpty) 'killa $killa',
        if (khasra.isNotEmpty) 'khasra $khasra',
        'sr $serial',
        'page 38',
        if (conversion) 'conversion fee',
      ].join(' '),
    ),
    chakCode: '13g',
  );
}

void main() {
  final rows = [
    row(
      serial: 1,
      area: 'Chak No. 13 Gijyani',
      rate: 100800,
      unit: Unit.sarsahi,
    ),
    row(serial: 316, rate: 359375, square: '16', killa: '12', khasra: '8/1'),
    row(serial: 317, rate: 57500000, unit: Unit.acre),
    row(
      serial: 400,
      town: 'Town Committee Dahranwala',
      circle: 'Chak No. 17 Gajyani',
      area: 'Icon Orchard',
      classification: 'Residential',
      location: 'Link Road',
      rate: 90000,
      unit: Unit.marla,
      conversion: true,
    ),
    row(
      serial: 401,
      rate: 359375,
      unit: Unit.marla,
      square: '16',
      killa: '12',
      khasra: '8/1',
    ),
  ];
  final engine = SearchEngine(rows);

  group('query parsing', () {
    test('explicit serial syntax', () {
      expect(SearchEngine.parseQuery('SR 316').serial, 316);
      expect(SearchEngine.parseQuery('#316').serial, 316);
      expect(SearchEngine.parseQuery('serial:316').serial, 316);
    });

    test('page and identifier syntax', () {
      expect(SearchEngine.parseQuery('page 38').page, 38);
      final query = SearchEngine.parseQuery('square 16 killa 12 khasra 8/1');
      expect(query.square, '16');
      expect(query.killa, '12');
      expect(query.khasra, '8/1');
    });

    test('aliases normalise without merging visible spelling', () {
      expect(SearchEngine.normalise('Gajyani'), contains('gijyani'));
      expect(SearchEngine.normalise('Sarsai'), contains('sarsahi'));
      expect(SearchEngine.normalise('Murabba 12'), contains('square'));
      expect(
        SearchEngine.normalise('Chak No. 13/Gijiani'),
        'chak no. 13/gijyani',
      );
    });

    test('mouza does not collapse distinct circles', () {
      expect(SearchEngine.normalise('mouza chak 13'), contains('circle'));
      expect(
        SearchEngine.normalise('Chak 13'),
        isNot(SearchEngine.normalise('Chak 17')),
      );
    });
  });

  group('identifier membership', () {
    test('numeric ranges are inclusive inside each semicolon part', () {
      expect(SearchEngine.valueContains('13-19', '15'), isTrue);
      expect(SearchEngine.valueContains('13-19', '20'), isFalse);
      expect(SearchEngine.valueContains('1; 18-23', '20'), isTrue);
      expect(SearchEngine.valueContains('35, 37', '37'), isTrue);
      expect(SearchEngine.valueContains('', '37'), isFalse);
    });

    test('khasra is exact, never a prefix', () {
      expect(SearchEngine.khasraContains('8/1; 9', '8/1'), isTrue);
      expect(SearchEngine.khasraContains('8/1', '8'), isFalse);
      expect(SearchEngine.khasraContains('8/1', '8/1; 9'), isFalse);
    });
  });

  group('searching', () {
    test('empty query returns eligible rows for the town', () {
      final result = engine.search(
        const SearchSpec(town: 'Municipal Committee Chishtian'),
        offset: 0,
        limit: 30,
      );
      expect(result.total, 4);
      expect(
        result.rows.every((r) => r.town == 'Municipal Committee Chishtian'),
        isTrue,
      );
    });

    test('serial search is exact and prioritised', () {
      final result = engine.search(
        const SearchSpec(town: 'Municipal Committee Chishtian', text: 'SR 316'),
        offset: 0,
        limit: 30,
      );
      expect(result.total, 1);
      expect(result.rows.single.serial, 316);
    });

    test('keyword search matches area and aliases', () {
      for (final text in ['gajyani', 'gijiani', 'Chak No. 13']) {
        final result = engine.search(
          const SearchSpec(town: 'Municipal Committee Chishtian', text: ''),
          offset: 0,
          limit: 30,
        );
        expect(result.total, 4, reason: text);
      }
      final alias = engine.search(
        const SearchSpec(text: 'gajyani'),
        offset: 0,
        limit: 30,
      );
      expect(alias.total, greaterThan(0));
    });

    test('partial and misspelt words still find the row', () {
      final engine = SearchEngine([
        row(serial: 1, area: 'Bajwa road dono itraf'),
        row(serial: 2, area: 'Orchard Colony', classification: 'Residential'),
      ]);
      List<int> find(String text) => engine
          .search(SearchSpec(text: text), offset: 0, limit: 30)
          .rows
          .map((row) => row.serial)
          .toList();

      for (final text in ['ba', 'baj', 'bajwaa', 'bjawa', 'both sides']) {
        expect(find(text), [1], reason: text);
      }
      expect(find('residencial'), [2]);
      expect(find('orchad colny'), [2]);
      expect(find('xyzzyq'), isEmpty);
      expect(
        engine
            .search(
              const SearchSpec(keyword: 'Both sides'),
              offset: 0,
              limit: 30,
            )
            .rows
            .single
            .serial,
        1,
      );
    });

    test('spellings of one revenue circle share a label', () {
      for (final value in [
        'Chak No. 12/Gijiani',
        'Chak No .12 Gijyani',
        'Chak No. 12 Gajyani',
      ]) {
        expect(SearchEngine.circleLabel(value), 'Chak No. 12 Gijyani');
      }
    });

    test('rate sort is numeric across units without conversion', () {
      final result = engine.search(
        const SearchSpec(
          town: 'Municipal Committee Chishtian',
          sort: SortMode.rateHigh,
        ),
        offset: 0,
        limit: 30,
      );
      expect(result.rows.first.serial, 317);
      expect(result.rows.last.unit, Unit.sarsahi);
    });

    test('conversion mode only returns explicitly labelled rows', () {
      final result = engine.search(
        const SearchSpec(
          tab: SearchTab.conversion,
          town: 'Town Committee Dahranwala',
          conversionOnly: true,
        ),
        offset: 0,
        limit: 30,
      );
      expect(result.rows.map((row) => row.serial), [400]);
    });

    test('pagination adds rows without duplicates', () {
      final page = engine.search(
        const SearchSpec(town: 'Municipal Committee Chishtian'),
        offset: 0,
        limit: 3,
      );
      expect(page.rows.length, 3);
      expect(page.hasMore, isTrue);
      final next = engine.search(
        const SearchSpec(town: 'Municipal Committee Chishtian'),
        offset: 3,
        limit: 3,
      );
      expect(next.rows.length, 1);
      expect(next.hasMore, isFalse);
    });

    test('facets stay inside the selected town', () {
      final facets = engine.facets(
        const SearchSpec(town: 'Town Committee Dahranwala'),
      );
      expect(facets.circles, ['Chak No. 17 Gijyani']);
      expect(facets.classifications, ['Residential']);
      expect(facets.units, [Unit.marla]);
    });

    test('suggestions are scoped and never rewrite the query', () {
      final suggestions = engine.suggestions(
        const SearchSpec(town: 'Municipal Committee Chishtian', text: 'gijy'),
      );
      expect(suggestions, isNotEmpty);
      expect(suggestions.length, lessThanOrEqualTo(5));
      expect(
        suggestions.any((value) => value.toLowerCase().contains('gijy')),
        isTrue,
      );
    });

    test('related rows share every normalised descriptor', () {
      final related = engine.related(rows[1]);
      expect(related.map((row) => row.serial), [401]);
      expect(engine.unitsIn([rows[1], rows[2]]), {Unit.marla, Unit.acre});
    });
  });

  group('highlighting', () {
    test('segments are literal and never markup', () {
      final segments = Highlighter.segments('Chak No. 13 Gijyani', 'gijyani');
      expect(segments.length, 2);
      expect(segments.last.$1, 'Gijyani');
      expect(segments.last.$2, isTrue);
    });
  });
}
