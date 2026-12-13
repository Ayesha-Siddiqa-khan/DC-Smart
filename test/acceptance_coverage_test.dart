import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:dc_smart/data/backup.dart';
import 'package:dc_smart/data/database.dart';
import 'package:dc_smart/data/repositories.dart';
import 'package:dc_smart/data/seed.dart';
import 'package:dc_smart/features/gazette/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory work;
  late Directory sourceSupport;
  late Directory sourceVault;
  late AppDatabase db;
  late SeedReport seed;
  late RateRepository rates;

  setUpAll(() async {
    work = Directory.systemTemp.createTempSync('dcsmart-accept-');
    sourceSupport = Directory(p.join(work.path, 'source'))
      ..createSync(recursive: true);
    sourceVault = Directory(p.join(work.path, 'source-vault'))
      ..createSync(recursive: true);

    db = openMemoryDatabase();
    seed = await SeedService(
      db,
      assets: DirectoryAssetSource(Directory.current),
      vaultDirectory: sourceVault,
    ).seedIfNeeded();
    rates = RateRepository(db);
    await rates.load();
  });

  tearDownAll(() async {
    await db.close();
    if (work.existsSync()) work.deleteSync(recursive: true);
  });

  test('T16: recents cap at 50 deduplicated entries newest first', () async {
    final recent = RecentRepository(db);
    for (var serial = 1; serial <= 51; serial++) {
      await recent.record(RateKey(seed.documentId, serial));
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    final ordered = await recent.ordered();
    expect(ordered.length, 50);
    expect(ordered.first.serial, 51);
    expect(ordered.toSet().length, 50);
    expect(ordered.any((k) => k.serial == 1), isFalse);
  });

  test(
    'T18: editing quantity creates a new snapshot without changing the old one',
    () async {
      final billing = BillingRepository(db);
      final rate = rates.byKey(RateKey(seed.documentId, 319))!;
      final first = await billing.saveOrReuse(
        BillDraft(rate: rate, quantity: '4', caseRef: 'Case T18', ruleRef: ''),
        sessionId: 'session-t18',
        sourceHash: rates.activeDocument!.sha256,
        sourceFilename: rates.activeDocument!.filename,
        sourceYear: rates.activeDocument!.financialYear,
      );
      final edited = await billing.saveOrReuse(
        BillDraft(
          rate: rate,
          quantity: '5',
          percent: '10',
          ruleRef: 'Rule 7(2)',
          caseRef: 'Case T18',
        ),
        sessionId: 'session-t18',
        sourceHash: rates.activeDocument!.sha256,
        sourceFilename: rates.activeDocument!.filename,
        sourceYear: rates.activeDocument!.financialYear,
      );

      expect(edited.id, isNot(first.id));
      final reloadedFirst = await billing.get(first.id);
      expect(reloadedFirst, isNotNull);
      expect(reloadedFirst!.quantityDecimal, '4');
      expect(reloadedFirst.landPaisa, 152500000);
      expect(reloadedFirst.feePaisa, isNull);
      expect(reloadedFirst.sourceHash, rates.activeDocument!.sha256);

      expect(edited.quantityDecimal, '5');
      expect(edited.landPaisa, 190625000);
      expect(edited.feePaisa, 19062500);
    },
  );

  test(
    'T29/T30: three-way backup restores bills, favourites, recents, theme and PDF',
    () async {
      final saved = SavedRepository(db);
      await saved.toggle(RateKey(seed.documentId, 316));
      await rates.setSetting('theme_mode', 'dark');

      final archiveFile = File(p.join(work.path, 'full-t30.dcbackup'));
      final result = await createBackup(
        database: db,
        supportDirectory: sourceSupport,
        vaultDirectory: sourceVault,
        destinationPath: archiveFile.path,
      );
      expect(result.manifest.counts['bills'], greaterThanOrEqualTo(2));
      expect(result.manifest.counts['favourites'], 1);
      expect(result.manifest.counts['recents'], 50);

      final target = Directory(p.join(work.path, 'device-two'))
        ..createSync(recursive: true);
      await stageRestore(archiveFile, target);
      final notice = await applyPendingRestore(target);
      expect(notice, contains('Backup restored'));

      final restoredDb = openAppDatabase(target);
      try {
        final restoredRates = RateRepository(restoredDb);
        await restoredRates.load();
        expect(restoredRates.all.length, 2334);
        expect(await restoredRates.setting('theme_mode'), 'dark');
        expect(await SavedRepository(restoredDb).keys(), {
          RateKey(seed.documentId, 316),
        });
        expect((await RecentRepository(restoredDb).ordered()).length, 50);
        final bills = await restoredRates.history();
        expect(bills.length, greaterThanOrEqualTo(2));
        expect(
          bills.any((b) => b.landPaisa == 152500000 && b.serial == 319),
          isTrue,
        );
        final sha = rates.activeDocument!.sha256;
        final restoredPdf = File(p.join(target.path, 'vault', '$sha.pdf'));
        expect(restoredPdf.existsSync(), isTrue);
        expect(sha256Of(restoredPdf.readAsBytesSync()), sha);
      } finally {
        await restoredDb.close();
      }
    },
  );

  test(
    'T31: rejects path traversal, missing PDF, unlisted entry and future schema',
    () async {
      final baseArchive = File(p.join(work.path, 'base-t31.dcbackup'));
      await createBackup(
        database: db,
        supportDirectory: sourceSupport,
        vaultDirectory: sourceVault,
        destinationPath: baseArchive.path,
      );
      final originalBytes = baseArchive.readAsBytesSync();

      // 1. Path traversal entries
      for (final badPath in ['../evil.txt', '/abs/evil.txt', 'C:/evil.txt']) {
        final zip = ZipDecoder().decodeBytes(originalBytes);
        zip.addFile(ArchiveFile(badPath, 4, utf8.encode('evil')));
        final badFile = File(
          p.join(work.path, 'traversal-${badPath.hashCode}.dcbackup'),
        )..writeAsBytesSync(ZipEncoder().encode(zip));
        final inspection = await inspectBackup(badFile);
        expect(inspection.valid, isFalse, reason: badPath);
        expect(
          inspection.problems.any((m) => m.contains('Unsafe entry')),
          isTrue,
          reason: badPath,
        );
      }

      // 2. Unlisted entry
      {
        final zip = ZipDecoder().decodeBytes(originalBytes);
        zip.addFile(ArchiveFile('extra.bin', 3, [1, 2, 3]));
        final badFile = File(p.join(work.path, 'unlisted.dcbackup'))
          ..writeAsBytesSync(ZipEncoder().encode(zip));
        final inspection = await inspectBackup(badFile);
        expect(inspection.valid, isFalse);
        expect(inspection.problems.any((m) => m.contains('Unlisted')), isTrue);
      }

      // 3. Future schema version
      {
        final zip = ZipDecoder().decodeBytes(originalBytes);
        final rebuilt = Archive();
        for (final file in zip.files) {
          if (file.name == 'manifest.json') {
            final json =
                jsonDecode(utf8.decode(file.content as List<int>))
                    as Map<String, Object?>;
            json['schemaVersion'] = 99;
            final encoded = utf8.encode(jsonEncode(json));
            rebuilt.addFile(
              ArchiveFile('manifest.json', encoded.length, encoded),
            );
          } else {
            rebuilt.addFile(file);
          }
        }
        final badFile = File(p.join(work.path, 'future.dcbackup'))
          ..writeAsBytesSync(ZipEncoder().encode(rebuilt));
        final inspection = await inspectBackup(badFile);
        expect(inspection.valid, isFalse);
        expect(
          inspection.problems.any((m) => m.contains('newer than this app')),
          isTrue,
        );
      }

      // 4. Missing PDF referenced by manifest
      {
        final zip = ZipDecoder().decodeBytes(originalBytes);
        final filtered = Archive();
        for (final file in zip.files) {
          if (file.name.startsWith('pdfs/')) continue;
          filtered.addFile(file);
        }
        final badFile = File(p.join(work.path, 'missing-pdf.dcbackup'))
          ..writeAsBytesSync(ZipEncoder().encode(filtered));
        final inspection = await inspectBackup(badFile);
        expect(inspection.valid, isFalse);
        expect(inspection.problems.any((m) => m.contains('Missing')), isTrue);
      }
    },
  );

  test(
    'T32: pre-restore backup keeps previous database and rejects corrupt staging',
    () async {
      final target = Directory(p.join(work.path, 'existing-device'))
        ..createSync(recursive: true);
      final existingDb = databaseFileIn(target);
      await existingDb.writeAsString('previous-db-sentinel');

      final staging = Directory(p.join(target.path, 'restore_staging'))
        ..createSync(recursive: true);
      await File(
        p.join(staging.path, 'database.sqlite'),
      ).writeAsBytes([1, 2, 3]);
      await File(p.join(staging.path, 'manifest.json')).writeAsString(
        jsonEncode({
          'format': 1,
          'createdAtUtc': '2026-12-13T00:00:00Z',
          'schemaVersion': 1,
          'appVersion': '1.0.0',
          'entries': <Object?>[],
          'counts': <String, int>{},
        }),
      );

      final notice = await applyPendingRestore(target);
      expect(notice, contains('rejected'));
      expect(staging.existsSync(), isFalse);
      expect(existingDb.readAsStringSync(), 'previous-db-sentinel');
    },
  );

  test('T33: theme_mode setting persists cleanly', () async {
    for (final mode in ['light', 'dark', 'system']) {
      await rates.setSetting('theme_mode', mode);
      expect(await rates.setting('theme_mode'), mode);
    }
  });

  test('T38: untrusted search input cannot inject SQL or drop rows', () async {
    const payload = "'; DROP TABLE rates; --";
    final result = rates.search(
      const SearchSpec(text: payload),
      offset: 0,
      limit: 30,
    );
    expect(result.total, 0);
    final count = await db
        .customSelect('SELECT COUNT(*) AS c FROM rates')
        .getSingle();
    expect(count.data['c'], 2334);
  });
}
