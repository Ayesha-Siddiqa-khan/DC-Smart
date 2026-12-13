import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dc_smart/features/gazette/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Map<String, Object?> seed;

  setUpAll(() {
    final file = File('assets/gazette/seed.json');
    seed = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  });

  test('the bundled manifest describes the 2026-27 Chishtian Gazette', () {
    final document = seed['document'] as Map<String, Object?>;
    expect(document['district'], 'Bahawalnagar');
    expect(document['tehsil'], 'Chishtian');
    expect(document['financial_year'], '2026-27');
    expect(document['page_count'], 253);
    expect(document['parser_version'], 'dcsmart-seed-extract/2.0');
  });

  test('the bundled PDF matches the recorded SHA-256 and byte length', () {
    final document = seed['document'] as Map<String, Object?>;
    final pdf = File('assets/gazette/Urban_Bahawalnagar_Chishtian_2026-27.pdf');
    expect(pdf.existsSync(), isTrue);
    final bytes = pdf.readAsBytesSync();
    expect(sha256.convert(bytes).toString(), document['sha256']);
    expect(bytes.length, document['byte_length']);
  });

  test('2,334 rows with contiguous serials and 253 page texts', () {
    final rates = (seed['rates'] as List).cast<Map<String, Object?>>();
    final pages = (seed['pages'] as List).cast<Map<String, Object?>>();
    expect(rates.length, 2334);
    expect(pages.length, 253);

    final serials = rates.map((row) => (row['serial'] as num).toInt()).toList();
    expect(serials, List.generate(2334, (index) => index + 1));

    final pageNumbers = pages
        .map((page) => (page['page_no'] as num).toInt())
        .toList();
    expect(pageNumbers, List.generate(253, (index) => index + 1));
    expect(pages.every((page) => (page['text'] as String).isNotEmpty), isTrue);
  });

  test('town counts match the baseline: 2,076 / 43 / 215', () {
    final rates = (seed['rates'] as List).cast<Map<String, Object?>>();
    final counts = <String, int>{};
    for (final row in rates) {
      final town = row['town'] as String;
      counts[town] = (counts[town] ?? 0) + 1;
    }
    expect(counts, {
      'Municipal Committee Chishtian': 2076,
      'Tehsil Council Chishtian': 43,
      'Town Committee Dahranwala': 215,
    });
  });

  test('44 explicit conversion rows and only legal units', () {
    final rates = (seed['rates'] as List).cast<Map<String, Object?>>();
    final conversion = rates.where((row) {
      final text =
          '${row['property_area']} ${row['classification']} ${row['location']}'
              .toLowerCase();
      return text.contains('conversion');
    }).toList();
    expect(conversion.length, 44);

    final units = rates.map((row) => row['unit']).toSet();
    expect(units, {'Marla', 'Sarsahi', 'Kanal', 'Acre'});

    for (final row in rates) {
      final raw = row['dc_rate_raw'] as String;
      expect(
        RegExp(r'^\d{1,3}(,\d{3})*$|^\d+$').hasMatch(raw),
        isTrue,
        reason: 'SR ${row['serial']} has rate "$raw"',
      );
      expect(Unit.parse(row['unit'] as String), isNotNull);
    }
  });

  test('the PRD samples are preserved verbatim', () {
    final rates = (seed['rates'] as List).cast<Map<String, Object?>>();
    final bySerial = {
      for (final row in rates) (row['serial'] as num).toInt(): row,
    };
    expect(bySerial[316]!['dc_rate_raw'], '359,375');
    expect(bySerial[316]!['unit'], 'Marla');
    expect(bySerial[316]!['page_no'], 38);
    expect(bySerial[317]!['dc_rate_raw'], '57,500,000');
    expect(bySerial[317]!['unit'], 'Acre');
    expect(bySerial[319]!['dc_rate_raw'], '381,250');
  });

  test('blank identifiers are kept blank, never invented', () {
    final rates = (seed['rates'] as List).cast<Map<String, Object?>>();
    expect(rates.any((row) => (row['square_no'] as String).isEmpty), isTrue);
    expect(rates.any((row) => (row['khasra_no'] as String).isEmpty), isTrue);
    expect(
      rates.every((row) => (row['khasra_no'] as String).length <= 40),
      isTrue,
    );
  });
}
