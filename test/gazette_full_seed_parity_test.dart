import 'dart:convert';
import 'dart:io';

import 'package:dc_smart/features/gazette/data/gazette_table_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'GazetteTableParser extracts all 2,334 rows across 253 pages matching seed.json',
    () {
      final seed =
          jsonDecode(File('assets/gazette/seed.json').readAsStringSync())
              as Map<String, Object?>;
      final pages = (seed['pages'] as List).cast<Map<String, Object?>>();
      final expectedRates = (seed['rates'] as List)
          .cast<Map<String, Object?>>();

      final pageTexts = [for (final page in pages) page['text'] as String];
      expect(pageTexts.length, 253);

      final parsed = const GazetteTableParser().parsePages(pageTexts);
      expect(parsed.detectedFinancialYear, '2026-27');
      expect(parsed.detectedTehsil, 'Chishtian');

      final bySerial = <int, Map<String, Object?>>{
        for (final row in parsed.rows) (row['serial'] as num).toInt(): row,
      };
      final expectedBySerial = <int, Map<String, Object?>>{
        for (final row in expectedRates) (row['serial'] as num).toInt(): row,
      };

      expect(
        parsed.rows.length,
        2334,
        reason:
            'Extracted ${parsed.rows.length} rows instead of 2334; '
            'missing serials: ${expectedBySerial.keys.where((s) => !bySerial.containsKey(s)).take(10).toList()}',
      );
      expect(bySerial.keys.toList()..sort(), List.generate(2334, (i) => i + 1));

      final townCounts = <String, int>{};
      var conversionCount = 0;
      for (final serial in expectedBySerial.keys) {
        final expected = expectedBySerial[serial]!;
        final actual = bySerial[serial]!;
        expect(
          actual['page_no'],
          expected['page_no'],
          reason: 'SR $serial page_no',
        );
        expect(
          actual['dc_rate_raw'],
          expected['dc_rate_raw'],
          reason: 'SR $serial dc_rate_raw',
        );
        expect(actual['unit'], expected['unit'], reason: 'SR $serial unit');
        expect(actual['town'], expected['town'], reason: 'SR $serial town');
        final town = actual['town'] as String;
        townCounts[town] = (townCounts[town] ?? 0) + 1;
        final convText =
            '${actual['property_area']} ${actual['classification']} ${actual['location']}'
                .toLowerCase();
        if (convText.contains('conversion')) conversionCount++;
      }

      expect(townCounts, {
        'Municipal Committee Chishtian': 2076,
        'Tehsil Council Chishtian': 43,
        'Town Committee Dahranwala': 215,
      });
      expect(conversionCount, 44);
    },
  );
}
