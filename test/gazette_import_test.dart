import 'dart:convert';
import 'dart:io';

import 'package:dc_smart/data/database.dart';
import 'package:dc_smart/data/repositories.dart';
import 'package:dc_smart/data/seed.dart';
import 'package:dc_smart/data/vault_store_io.dart';
import 'package:dc_smart/data/vault_store_web.dart' show WebVaultStore;
import 'package:dc_smart/features/gazette/data/gazette_import_service.dart';
import 'package:dc_smart/features/gazette/data/gazette_table_parser.dart';
import 'package:dc_smart/features/gazette/data/pdf_text_extractor.dart';
import 'package:dc_smart/features/search/domain/search_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory work;
  late Directory vault;
  late AppDatabase db;
  late GazetteImportService service;

  setUpAll(() async {
    work = Directory.systemTemp.createTempSync('dcsmart-import-');
    vault = Directory(p.join(work.path, 'vault'))..createSync(recursive: true);
    db = openMemoryDatabase();
    await SeedService(
      db,
      assets: DirectoryAssetSource(Directory.current),
      vaultDirectory: vault,
    ).seedIfNeeded();
    service = GazetteImportService(db, vaultStore: IoVaultStore(vault));
  });

  tearDownAll(() async {
    await db.close();
    if (work.existsSync()) work.deleteSync(recursive: true);
  });

  test('direct PDF import reads the supplied Gazette and its towns', () async {
    final file = File(
      'assets/gazette/Urban_Bahawalnagar_Chishtian_2026-27.pdf',
    );
    final preview = await service.previewStructuredPdf(
      bytes: file.readAsBytesSync(),
      filename: 'local.pdf',
    );
    expect(preview.district, 'Bahawalnagar');
    expect(preview.rowCount, 2334);
    expect(
      preview.valid,
      isTrue,
      reason: preview.issues.take(3).map((i) => i.message).join(', '),
    );
    expect(preview.rawRates.map((row) => row['town']).toSet(), hasLength(3));
    expect(preview.rawRates[315]['page_no'], 38);

    // Every column the filters use must match the reference extraction.
    final reference =
        (jsonDecode(File('assets/gazette/seed.json').readAsStringSync())
                as Map)['rates']
            as List;
    final expected = {for (final r in reference) (r as Map)['serial']: r};
    final wrong = <String>[];
    for (final row in preview.rawRates) {
      final want = expected[row['serial']]!;
      for (final key in const [
        'town',
        'revenue_circle',
        'classification',
        'location',
        'unit',
        'dc_rate_raw',
      ]) {
        var got = '${row[key]}';
        var wanted = '${want[key]}';
        if (key == 'revenue_circle') {
          got = SearchEngine.circleLabel(got);
          wanted = SearchEngine.circleLabel(wanted);
        }
        if (got != wanted) wrong.add('SR ${row['serial']} $key: $got');
      }
    }
    expect(wrong, isEmpty);
  });

  test('browser PDF vault survives creating a new store', () async {
    final bytes = latin1.encode('%PDF-1.4 sample');
    final hash = sha256Hex(bytes);
    await WebVaultStore(db).savePdf(hash, bytes);
    expect(await WebVaultStore(db).readPdf(hash), bytes);
    expect((await WebVaultStore(db).listPdfs())['$hash.pdf'], bytes);
  });

  test('T25: rejects non-PDF files and deduplicates the bundled PDF', () async {
    final fake = File(p.join(work.path, 'notes.pdf'))
      ..writeAsStringSync('not a pdf at all');
    await expectLater(
      () => service.registerTextOnlyPdf(
        bytes: fake.readAsBytesSync(),
        filename: 'notes.pdf',
      ),
      throwsA(isA<FormatException>()),
    );

    final real = File(
      'assets/gazette/Urban_Bahawalnagar_Chishtian_2026-27.pdf',
    );
    final dup = await service.registerTextOnlyPdf(
      bytes: real.readAsBytesSync(),
      filename: 'Urban_Bahawalnagar_Chishtian_2026-27.pdf',
    );
    expect(dup.duplicate, isTrue);
    expect(dup.pageCount, 253);
  });

  test(
    'T25/T27: registers text-only PDF and flags scanned PDF as needs_ocr',
    () async {
      final minimalPdf = File(
        p.join(work.path, 'scanned.pdf'),
      )..writeAsStringSync('%PDF-1.4\n1 0 obj<< /Type /Page >>endobj\n%%EOF\n');
      final result = await service.registerTextOnlyPdf(
        bytes: minimalPdf.readAsBytesSync(),
        filename: 'scanned.pdf',
        district: 'Bahawalnagar',
        tehsil: 'Chishtian',
        financialYear: '2027-28',
      );
      expect(result.duplicate, isFalse);
      expect(result.hasReadableText, isFalse);

      final issues = await db.select(db.importIssues).get();
      expect(
        issues.any(
          (i) => i.documentId == result.documentId && i.code == 'needs_ocr',
        ),
        isTrue,
      );

      // Active rate document must remain unchanged.
      final active = await (db.select(
        db.settings,
      )..where((t) => t.key.equals('active_document_id'))).getSingle();
      expect(jsonDecode(active.valueJson), startsWith('gaz-'));
    },
  );

  test('PdfTextExtractor extracts literal text from BT/ET stream', () {
    const sample =
        '%PDF-1.4\n'
        '1 0 obj << /Type /Page >> endobj\n'
        '2 0 obj << /Length 40 >>\n'
        'stream\n'
        'BT /F1 12 Tf (Chishtian DC Rate 359,375) Tj ET\n'
        'endstream\nendobj\n%%EOF\n';
    final extracted = const PdfTextExtractor().extract(latin1.encode(sample));
    expect(extracted.pageCount, 1);
    expect(extracted.hasReadableText, isTrue);
    expect(extracted.pages.first, contains('Chishtian DC Rate 359,375'));
  });

  test(
    'T26: validates and atomically publishes a structured Gazette package',
    () async {
      final package = jsonEncode({
        'document': {
          'filename': 'Test_Gazette_2027-28.json',
          'district': 'Bahawalnagar',
          'tehsil': 'Chishtian',
          'financial_year': '2027-28',
          'page_count': 1,
          'byte_length': 100,
        },
        'pages': [
          {'page_no': 1, 'text': 'Sample page 1 text'},
        ],
        'rates': [
          {
            'serial': 1,
            'page_no': 1,
            'tehsil': 'Chishtian',
            'town': 'Municipal Committee Chishtian',
            'revenue_circle': 'Chak No. 13 Gijyani',
            'property_area': 'Test Road Main Market',
            'classification': 'Commercial',
            'location': 'Main Road',
            'square_no': '',
            'killa_no': '',
            'khasra_no': '',
            'dc_rate_raw': '400,000',
            'unit': 'Marla',
            'structure_rate_raw': '',
          },
        ],
      });
      final preview = service.validateStructuredJson(
        package,
        filename: 'Test_Gazette_2027-28.json',
      );
      expect(preview.valid, isTrue, reason: preview.issues.toString());
      expect(preview.rowCount, 1);

      final published = await service.publishStructuredPreview(preview);
      expect(published.duplicate, isFalse);
      expect(published.rowsInserted, 1);
      expect(published.pagesInserted, 1);

      // Duplicate publish is safely ignored.
      final second = await service.publishStructuredPreview(preview);
      expect(second.duplicate, isTrue);
    },
  );

  test(
    'a downloaded PDF can be activated and retains its own town after seeding',
    () async {
      final original = RateRepository(db);
      await original.load();
      final seedId = original.activeDocument!.id;
      await original.saveDefaultTown('Town Committee Dahranwala');
      const lines = [
        'DISTRICT COLLECTOR, Rahim Yar Khan',
        '2027-28',
        'NAME OF TOWN',
        '1',
        'Municipal Committee Khan Pur',
        '2',
        'Tehsil Council Khan Pur',
        'Revenue',
        '1',
        'Khan Pur',
        'Municipal Committee Khan Pur',
        'Market',
        'Commercial',
        'Main Road',
        '500,000',
        'Marla',
        '1,997',
        '2',
        'Khan Pur',
        'Tehsil Council Khan Pur',
        'Colony',
        'Residential',
        'Link Road',
        '100,000',
        'Marla',
        '1,997',
      ];
      final bytes = latin1.encode(
        '%PDF-1.4\n1 0 obj<< /Type /Page >>endobj\nstream\n${lines.map((line) => 'BT ($line) Tj ET').join('\n')}\nendstream\n%%EOF',
      );
      const name = 'local.pdf';
      final text = await service.registerTextOnlyPdf(
        bytes: bytes,
        filename: name,
      );
      await expectLater(
        original.load(documentId: text.documentId),
        throwsArgumentError,
      );
      final preview = await service.previewStructuredPdf(
        bytes: bytes,
        filename: name,
      );
      expect(preview.district, 'Rahim Yar Khan');
      final result = await service.publishStructuredPreview(
        preview,
        pdfBytes: bytes,
      );
      expect(result.rowsInserted, 2);
      expect(await service.vaultStore.readPdf(preview.sha256), bytes);
      await original.load(documentId: result.documentId);
      expect(original.defaultTown, isNull);
      expect(original.towns, [
        'Municipal Committee Khan Pur',
        'Tehsil Council Khan Pur',
      ]);
      await original.saveDefaultTown('Tehsil Council Khan Pur');
      await SeedService(
        db,
        assets: DirectoryAssetSource(Directory.current),
        vaultDirectory: vault,
      ).seedIfNeeded();
      final restarted = RateRepository(db);
      await restarted.load();
      expect(restarted.activeDocument!.id, result.documentId);
      expect(restarted.defaultTown, 'Tehsil Council Khan Pur');
      await restarted.load(documentId: seedId);
      expect(restarted.defaultTown, 'Town Committee Dahranwala');
      await restarted.saveDefaultTown(null);
    },
  );

  test('T27/T28: blocks invalid rates, bad units and broken serials', () {
    final invalid = jsonEncode({
      'document': {
        'district': 'Bahawalnagar',
        'tehsil': 'Chishtian',
        'financial_year': '2027-28',
        'page_count': 1,
      },
      'rates': [
        {
          'serial': 1,
          'page_no': 1,
          'property_area': 'Area A',
          'dc_rate_raw': 'not-a-rate',
          'unit': 'Bigha',
        },
        {
          'serial': 3,
          'page_no': 1,
          'property_area': 'Area B',
          'dc_rate_raw': '100,000',
          'unit': 'Marla',
        },
      ],
    });
    final preview = service.validateStructuredJson(
      invalid,
      filename: 'broken.json',
    );
    expect(preview.valid, isFalse);
    expect(preview.issues.any((i) => i.code == 'invalid_rate'), isTrue);
    expect(preview.issues.any((i) => i.code == 'invalid_unit'), isTrue);
    expect(
      preview.issues.any((i) => i.code == 'non_contiguous_serial'),
      isTrue,
    );
    expect(
      () => service.publishStructuredPreview(preview),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'GazetteTableParser extracts SR316-SR319 verbatim from real page 38 text',
    () {
      final seed =
          jsonDecode(File('assets/gazette/seed.json').readAsStringSync())
              as Map<String, Object?>;
      final pages = (seed['pages'] as List).cast<Map<String, Object?>>();
      final page38 =
          pages.firstWhere((p) => (p['page_no'] as num).toInt() == 38)['text']
              as String;
      final parsed = const GazetteTableParser().parsePages([page38]);
      expect(parsed.detectedFinancialYear, '2026-27');
      expect(parsed.detectedTehsil, 'Chishtian');
      final bySerial = {
        for (final row in parsed.rows) (row['serial'] as num).toInt(): row,
      };
      expect(bySerial[316]?['dc_rate_raw'], '359,375');
      expect(bySerial[316]?['unit'], 'Marla');
      expect(bySerial[317]?['dc_rate_raw'], '57,500,000');
      expect(bySerial[317]?['unit'], 'Acre');
      expect(bySerial[318]?['dc_rate_raw'], '64,050,000');
      expect(bySerial[319]?['dc_rate_raw'], '381,250');
      expect(bySerial[319]?['unit'], 'Marla');
    },
  );
}
