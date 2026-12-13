import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:dc_smart/data/backup.dart';
import 'package:dc_smart/data/database.dart';
import 'package:dc_smart/data/seed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory work;
  late Directory sourceSupport;
  late Directory sourceVault;
  late AppDatabase db;
  late File archiveFile;

  setUpAll(() async {
    work = Directory.systemTemp.createTempSync('dcsmart-backup-');
    sourceSupport = Directory(p.join(work.path, 'source'))
      ..createSync(recursive: true);
    sourceVault = Directory(p.join(work.path, 'source-vault'))
      ..createSync(recursive: true);
    await File(
      p.join(sourceVault.path, 'abc.pdf'),
    ).writeAsBytes([37, 80, 68, 70]);

    db = openMemoryDatabase();
    await SeedService(
      db,
      assets: DirectoryAssetSource(Directory.current),
      vaultDirectory: sourceVault,
    ).seedIfNeeded();

    archiveFile = File(p.join(work.path, 'backup.dcbackup'));
    await createBackup(
      database: db,
      supportDirectory: sourceSupport,
      vaultDirectory: sourceVault,
      destinationPath: archiveFile.path,
    );
  });

  tearDownAll(() async {
    await db.close();
    if (work.existsSync()) work.deleteSync(recursive: true);
  });

  test('backup is a verified archive with manifest and source PDF', () async {
    final inspection = await inspectBackup(archiveFile);
    expect(inspection.valid, isTrue, reason: inspection.problems.join(' '));
    expect(inspection.manifest!.counts['rates'], 2334);
    expect(inspection.manifest!.counts['pages'], 253);
    expect(inspection.manifest!.schemaVersion, 1);
    expect(inspection.pdfs.keys, contains('abc.pdf'));

    final entries = inspection.manifest!.entries
        .map((entry) => entry.name)
        .toList();
    expect(entries, contains('database.sqlite'));
    expect(entries, contains('pdfs/abc.pdf'));
    expect(
      entries.any((name) => name.startsWith('/') || name.contains('..')),
      isFalse,
    );
  });

  test('tampered checksums are rejected', () async {
    final bytes = archiveFile.readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(bytes);
    final databaseEntry = archive.files.firstWhere(
      (file) => file.name == 'database.sqlite',
    );
    final tampered = List<int>.from(databaseEntry.content as List<int>);
    tampered[0] = (tampered[0] + 1) % 256;
    archive.addFile(ArchiveFile('database.sqlite', tampered.length, tampered));
    final broken = File(p.join(work.path, 'tampered.dcbackup'))
      ..writeAsBytesSync(ZipEncoder().encode(archive));

    final inspection = await inspectBackup(broken);
    expect(inspection.valid, isFalse);
    expect(
      inspection.problems.any((problem) => problem.contains('Checksum')),
      isTrue,
    );
  });

  test(
    'non-archive files are rejected without touching the database',
    () async {
      final fake = File(p.join(work.path, 'fake.dcbackup'))
        ..writeAsStringSync('not a zip');
      final inspection = await inspectBackup(fake);
      expect(inspection.valid, isFalse);
      expect(
        inspection.problems.join(' '),
        contains('readable backup archive'),
      );
    },
  );

  test(
    'restore stages, then applies once into an empty installation',
    () async {
      final target = Directory(p.join(work.path, 'target'))
        ..createSync(recursive: true);
      final summary = await stageRestore(archiveFile, target);
      expect(summary, contains('2334 rates'));
      expect(
        Directory(p.join(target.path, 'restore_staging')).existsSync(),
        isTrue,
      );

      final notice = await applyPendingRestore(target);
      expect(notice, contains('restored'));
      expect(
        Directory(p.join(target.path, 'restore_staging')).existsSync(),
        isFalse,
      );
      expect(
        File(p.join(target.path, 'vault', 'abc.pdf')).existsSync(),
        isTrue,
      );

      final restored = openAppDatabase(target);
      try {
        final count = await restored
            .customSelect('SELECT COUNT(*) AS c FROM rates')
            .getSingle();
        expect(count.data['c'], 2334);
        final check = await restored
            .customSelect('PRAGMA integrity_check')
            .getSingle();
        expect('${check.data.values.first}'.toLowerCase(), 'ok');
      } finally {
        await restored.close();
      }
    },
  );

  test('history JSON export keeps snapshots but never the PDFs', () async {
    final output = File(p.join(work.path, 'history.json'));
    await exportHistoryJson(database: db, destination: output);
    final decoded =
        jsonDecode(output.readAsStringSync()) as Map<String, Object?>;
    expect(decoded['format'], 'dcsmart-history');
    expect(decoded['version'], 2);
    expect(decoded['bills'], isA<List<Object?>>());
    expect(output.readAsStringSync(), isNot(contains('%PDF')));
  });
}
