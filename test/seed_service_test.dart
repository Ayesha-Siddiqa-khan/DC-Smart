import 'dart:io';

import 'package:dc_smart/data/database.dart';
import 'package:dc_smart/data/repositories.dart';
import 'package:dc_smart/data/seed.dart';
import 'package:dc_smart/features/gazette/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late Directory support;
  late SeedReport report;
  late RateRepository rates;

  setUpAll(() async {
    support = Directory.systemTemp.createTempSync('dcsmart-test-');
    db = openMemoryDatabase();
    final seed = SeedService(
      db,
      assets: DirectoryAssetSource(Directory.current),
      vaultDirectory: Directory(('${support.path}/vault')),
    );
    report = await seed.seedIfNeeded();
    rates = RateRepository(db);
    await rates.load();
  });

  tearDownAll(() async {
    await db.close();
    if (support.existsSync()) support.deleteSync(recursive: true);
  });

  test('seeds once and reuses the same document on a second call', () async {
    expect(report.inserted, isTrue);
    expect(report.rows, 2334);
    expect(report.pages, 253);

    final again = await SeedService(
      db,
      assets: DirectoryAssetSource(Directory.current),
      vaultDirectory: Directory(('${support.path}/vault')),
    ).seedIfNeeded();
    expect(again.inserted, isFalse);
    expect(again.documentId, report.documentId);

    final count = await db
        .customSelect('SELECT COUNT(*) AS c FROM rates')
        .getSingle();
    expect(count.data['c'], 2334);
    final pages = await db
        .customSelect('SELECT COUNT(*) AS c FROM pages')
        .getSingle();
    expect(pages.data['c'], 253);
  });

  test('active document, rows and facets drive the real library', () async {
    expect(rates.activeDocument, isNotNull);
    expect(rates.activeDocument!.financialYear, '2026-27');
    expect(rates.all.length, 2334);
    expect(rates.byKey(RateKey(report.documentId, 316))!.dcRatePkr, 359375);
    expect(rates.byKey(RateKey(report.documentId, 316))!.pageNo, 38);
    expect(rates.countFor('town:Town Committee Dahranwala'), 215);
  });

  test('worksheets reuse identical input and never duplicate', () async {
    final billing = BillingRepository(db);
    final rate = rates.byKey(RateKey(report.documentId, 319))!;
    final draft = BillDraft(
      rate: rate,
      quantity: '4',
      percent: '10',
      caseRef: 'File MC-19',
      ruleRef: 'Rule 7(2)',
    );
    final first = await billing.saveOrReuse(
      draft,
      sessionId: 'session-a',
      sourceHash: rates.activeDocument!.sha256,
      sourceFilename: rates.activeDocument!.filename,
      sourceYear: '2026-27',
    );
    final second = await billing.saveOrReuse(
      draft,
      sessionId: 'session-a',
      sourceHash: rates.activeDocument!.sha256,
      sourceFilename: rates.activeDocument!.filename,
      sourceYear: '2026-27',
    );
    expect(first.id, second.id);
    expect(first.landPaisa, 152500000);
    expect(first.feePaisa, 15250000);
    expect(first.snapshotJson, contains('381,250'));
    expect(await rates.history(), hasLength(1));

    final search = await billing.search('MC-19');
    expect(search, hasLength(1));
    await billing.delete(first.id);
    expect(await rates.history(), isEmpty);
  });

  test('favourites persist and recents stay deduplicated', () async {
    final saved = SavedRepository(db);
    final recent = RecentRepository(db);
    final key = RateKey(report.documentId, 316);
    expect(await saved.keys(), isEmpty);
    expect(await saved.toggle(key), isTrue);
    expect(await saved.keys(), {key});
    expect(await saved.toggle(key), isFalse);
    expect(await saved.keys(), isEmpty);

    await recent.record(key);
    await recent.record(RateKey(report.documentId, 317));
    await recent.record(key);
    final ordered = await recent.ordered();
    expect(ordered.first, key);
    expect(ordered.length, 2);
  });

  test('page text search matches pages and keeps provenance', () async {
    final pages = PageTextRepository(db);
    await pages.load(report.documentId);
    expect(pages.pages.length, 253);
    final hits = pages.search('conversion fee');
    expect(hits, isNotEmpty);
    expect(hits.every((hit) => hit.pageNo >= 1 && hit.pageNo <= 253), isTrue);
    expect(hits.any((hit) => hit.pageNo == 38), isTrue);
  });
}
