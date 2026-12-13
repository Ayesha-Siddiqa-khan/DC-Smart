import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../core/app_info.dart';
import 'database.dart';
import 'platform_backup.dart' show AppBackupException;

export 'platform_backup.dart' show AppBackupException;

const String backupSuffix = '.dcbackup';
const int maxBackupBytes = 512 * 1024 * 1024;

String sha256Of(List<int> bytes) => sha256.convert(bytes).toString();

File databaseFileIn(Directory support) =>
    File(p.join(support.path, 'dcsmart.sqlite'));

class BackupEntry {
  const BackupEntry(this.name, this.size, this.sha256);
  final String name;
  final int size;
  final String sha256;
}

class BackupManifest {
  const BackupManifest({
    required this.createdAtUtc,
    required this.schemaVersion,
    required this.appVersion,
    required this.entries,
    required this.counts,
  });

  final String createdAtUtc;
  final int schemaVersion;
  final String appVersion;
  final List<BackupEntry> entries;
  final Map<String, int> counts;

  Map<String, Object?> toJson() => {
    'format': 1,
    'suffix': backupSuffix,
    'createdAtUtc': createdAtUtc,
    'schemaVersion': schemaVersion,
    'appVersion': appVersion,
    'counts': counts,
    'entries': [
      for (final entry in entries)
        {'name': entry.name, 'size': entry.size, 'sha256': entry.sha256},
    ],
  };

  static BackupManifest fromJson(Map<String, Object?> json) {
    final entries = (json['entries'] as List)
        .cast<Map<String, Object?>>()
        .map(
          (entry) => BackupEntry(
            '${entry['name']}',
            (entry['size'] as num).toInt(),
            '${entry['sha256']}',
          ),
        )
        .toList(growable: false);
    return BackupManifest(
      createdAtUtc: '${json['createdAtUtc']}',
      schemaVersion: (json['schemaVersion'] as num).toInt(),
      appVersion: '${json['appVersion']}',
      entries: entries,
      counts:
          (json['counts'] as Map?)?.map(
            (key, value) => MapEntry('$key', (value as num).toInt()),
          ) ??
          {},
    );
  }
}

class BackupInspection {
  const BackupInspection({
    required this.valid,
    required this.problems,
    this.manifest,
    this.databaseBytes,
    this.pdfs = const {},
  });

  final bool valid;
  final List<String> problems;
  final BackupManifest? manifest;
  final List<int>? databaseBytes;
  final Map<String, List<int>> pdfs;

  String get summary {
    final m = manifest;
    if (m == null) return problems.join(' ');
    final rows = m.counts['rates'] ?? 0;
    final bills = m.counts['bills'] ?? 0;
    final pages = m.counts['pages'] ?? 0;
    return 'Created ${m.createdAtUtc}, schema ${m.schemaVersion}, '
        '$rows rates, $pages pages, $bills saved worksheets, '
        '${pdfs.length} source PDF${pdfs.length == 1 ? '' : 's'}.';
  }
}

class BackupResult {
  const BackupResult({
    required this.path,
    required this.bytes,
    required this.manifest,
  });
  final String path;
  final int bytes;
  final BackupManifest manifest;
}

String _safeName(String name) {
  if (name.isEmpty) return '__empty__';
  if (name.startsWith('/') ||
      name.contains('\\') ||
      RegExp(r'^[a-zA-Z]:').hasMatch(name) ||
      name.split('/').contains('..')) {
    throw const FormatException('Unsafe entry name in backup.');
  }
  return name;
}

/// Creates a verified `.dcbackup` archive: manifest, consistent SQLite
/// snapshot and every source PDF currently in the vault.
Future<BackupResult> createBackup({
  required AppDatabase database,
  required Directory supportDirectory,
  required Directory vaultDirectory,
  required String destinationPath,
}) async {
  await database.checkpoint();

  final snapshot = File(
    p.join(supportDirectory.path, 'backup-snapshot.sqlite'),
  );
  if (await snapshot.exists()) await snapshot.delete();
  final escaped = snapshot.path.replaceAll("'", "''");
  await database.customStatement("VACUUM INTO '$escaped'");
  final databaseBytes = await snapshot.readAsBytes();
  await snapshot.delete();

  final counts = <String, int>{
    'documents':
        (await database.select(database.gazetteDocuments).get()).length,
    'pages': (await database.select(database.pages).get()).length,
    'rates': (await database.select(database.rates).get()).length,
    'bills': (await database.select(database.bills).get()).length,
    'favourites': (await database.select(database.favourites).get()).length,
    'recents': (await database.select(database.recents).get()).length,
  };

  final archive = Archive();
  final pdfFiles = <File>[];
  if (await vaultDirectory.exists()) {
    await for (final entity in vaultDirectory.list()) {
      if (entity is File && entity.path.toLowerCase().endsWith('.pdf')) {
        pdfFiles.add(entity);
      }
    }
  }
  pdfFiles.sort((a, b) => a.path.compareTo(b.path));

  final entries = <BackupEntry>[];

  void addEntry(String name, List<int> bytes) {
    final safe = _safeName(name);
    archive.addFile(ArchiveFile(safe, bytes.length, bytes));
    entries.add(BackupEntry(safe, bytes.length, sha256Of(bytes)));
  }

  addEntry('database.sqlite', databaseBytes);
  for (final file in pdfFiles) {
    final name = p.basename(file.path);
    addEntry('pdfs/$name', await file.readAsBytes());
  }

  final manifest = BackupManifest(
    createdAtUtc: DateTime.now().toUtc().toIso8601String(),
    schemaVersion: database.schemaVersion,
    appVersion: kAppVersion,
    entries: entries,
    counts: counts,
  );
  final manifestBytes = utf8.encode(
    const JsonEncoder.withIndent('  ').convert(manifest.toJson()),
  );
  archive.addFile(
    ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
  );

  final encoded = ZipEncoder().encode(archive);
  final target = File(destinationPath);
  await target.parent.create(recursive: true);
  await target.writeAsBytes(encoded, flush: true);

  // Verify what was written, not what we intended to write.
  final reread = await inspectBackup(target);
  if (!reread.valid) {
    await target.delete();
    throw AppBackupException(
      'The backup failed verification: ${reread.problems.join(' ')}',
    );
  }
  return BackupResult(
    path: target.path,
    bytes: encoded.length,
    manifest: manifest,
  );
}

/// Reads and validates an archive without touching the live database.
Future<BackupInspection> inspectBackup(File file) async {
  final problems = <String>[];
  if (!await file.exists()) {
    return BackupInspection(
      valid: false,
      problems: ['The selected file no longer exists.'],
    );
  }
  final length = await file.length();
  if (length > maxBackupBytes) {
    return BackupInspection(
      valid: false,
      problems: ['The file is larger than the 512 MB limit.'],
    );
  }
  Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(await file.readAsBytes());
  } catch (error) {
    return BackupInspection(
      valid: false,
      problems: ['The file is not a readable backup archive.'],
    );
  }
  if (archive.files.isEmpty) {
    return BackupInspection(
      valid: false,
      problems: ['The file is not a readable backup archive.'],
    );
  }

  final seen = <String>{};
  final contents = <String, List<int>>{};
  for (final entry in archive.files) {
    if (!entry.isFile) continue;
    final name = entry.name;
    try {
      final safe = _safeName(name);
      if (!seen.add(safe)) {
        problems.add('Duplicate entry $safe.');
        continue;
      }
      final data = entry.content as List<int>;
      if (data.length > maxBackupBytes) {
        problems.add('Entry $safe is larger than the 512 MB limit.');
        continue;
      }
      contents[safe] = data;
    } on FormatException catch (error) {
      problems.add(error.message);
    }
  }

  final manifestBytes = contents['manifest.json'];
  if (manifestBytes == null) {
    problems.add('manifest.json is missing.');
    return BackupInspection(valid: false, problems: problems);
  }
  Map<String, Object?> manifestJson;
  try {
    manifestJson =
        jsonDecode(utf8.decode(manifestBytes)) as Map<String, Object?>;
  } catch (_) {
    return BackupInspection(
      valid: false,
      problems: ['manifest.json is not valid JSON.'],
    );
  }
  if (manifestJson['format'] != 1) {
    return BackupInspection(
      valid: false,
      problems: ['This backup was created by an unsupported format version.'],
    );
  }
  final manifest = BackupManifest.fromJson(manifestJson);
  if (manifest.schemaVersion > 1) {
    problems.add(
      'The backup uses database schema ${manifest.schemaVersion}, newer than this app.',
    );
  }

  for (final entry in manifest.entries) {
    final data = contents[entry.name];
    if (data == null) {
      problems.add('Missing entry ${entry.name}.');
      continue;
    }
    if (data.length != entry.size) {
      problems.add('Size mismatch for ${entry.name}.');
    }
    if (sha256Of(data) != entry.sha256) {
      problems.add('Checksum mismatch for ${entry.name}.');
    }
  }
  for (final name in contents.keys) {
    if (name == 'manifest.json') continue;
    if (!manifest.entries.any((entry) => entry.name == name)) {
      problems.add('Unlisted entry $name.');
    }
  }

  final databaseBytes = contents['database.sqlite'];
  if (databaseBytes == null) {
    problems.add('database.sqlite is missing.');
  } else {
    problems.addAll(_validateSqlite(databaseBytes, manifest));
  }

  final pdfs = <String, List<int>>{
    for (final entry in contents.entries)
      if (entry.key.startsWith('pdfs/')) p.basename(entry.key): entry.value,
  };

  return BackupInspection(
    valid: problems.isEmpty,
    problems: problems,
    manifest: manifest,
    databaseBytes: databaseBytes,
    pdfs: pdfs,
  );
}

List<String> _validateSqlite(List<int> bytes, BackupManifest manifest) {
  final problems = <String>[];
  final temp = File(
    p.join(
      Directory.systemTemp.path,
      'dcsmart-verify-${DateTime.now().microsecondsSinceEpoch}.sqlite',
    ),
  );
  try {
    temp.writeAsBytesSync(bytes);
    final db = sqlite.sqlite3.open(temp.path, mode: sqlite.OpenMode.readOnly);
    try {
      final check = db.select('PRAGMA integrity_check');
      final value = check.isEmpty
          ? ''
          : '${check.first.values.first}'.toLowerCase();
      if (value != 'ok') {
        problems.add('The snapshot database failed its integrity check.');
      }
      int countOf(String table) {
        try {
          return db.select('SELECT COUNT(*) AS c FROM $table').first['c']
              as int;
        } catch (_) {
          problems.add('Expected table $table is missing.');
          return -1;
        }
      }

      for (final table in [
        'gazette_documents',
        'pages',
        'rates',
        'bills',
        'favourites',
        'recents',
      ]) {
        final expected =
            manifest.counts[table == 'gazette_documents' ? 'documents' : table];
        final actual = countOf(table);
        if (expected != null && actual != expected) {
          problems.add(
            'Count mismatch for $table: expected $expected, found $actual.',
          );
        }
      }
    } finally {
      db.close();
    }
  } catch (error) {
    problems.add('The snapshot database could not be opened.');
  } finally {
    if (temp.existsSync()) {
      try {
        temp.deleteSync();
      } catch (_) {}
    }
  }
  return problems;
}

const String _stagingDirectory = 'restore_staging';

/// Stages a verified archive. Nothing live is replaced until the next launch,
/// when no connection holds the database file.
Future<String> stageRestore(File backup, Directory supportDirectory) async {
  final inspection = await inspectBackup(backup);
  if (!inspection.valid || inspection.databaseBytes == null) {
    throw AppBackupException(
      'This backup cannot be restored: ${inspection.problems.join(' ')}',
    );
  }
  final staging = Directory(p.join(supportDirectory.path, _stagingDirectory));
  if (await staging.exists()) await staging.delete(recursive: true);
  await staging.create(recursive: true);

  await File(
    p.join(staging.path, 'database.sqlite'),
  ).writeAsBytes(inspection.databaseBytes!, flush: true);
  final pdfs = Directory(p.join(staging.path, 'pdfs'));
  await pdfs.create(recursive: true);
  for (final entry in inspection.pdfs.entries) {
    await File(
      p.join(pdfs.path, entry.key),
    ).writeAsBytes(entry.value, flush: true);
  }
  await File(
    p.join(staging.path, 'manifest.json'),
  ).writeAsString(jsonEncode(inspection.manifest!.toJson()));
  return inspection.summary;
}

/// Applies a staged restore at startup. The current database and vault are
/// copied aside first, so a failure leaves the previous library intact.
Future<String?> applyPendingRestore(Directory supportDirectory) async {
  final staging = Directory(p.join(supportDirectory.path, _stagingDirectory));
  if (!await staging.exists()) return null;
  final stagedDb = File(p.join(staging.path, 'database.sqlite'));
  final manifestFile = File(p.join(staging.path, 'manifest.json'));
  if (!await stagedDb.exists() || !await manifestFile.exists()) {
    return null;
  }

  final manifest = BackupManifest.fromJson(
    jsonDecode(await manifestFile.readAsString()) as Map<String, Object?>,
  );
  final problems = _validateSqlite(await stagedDb.readAsBytes(), manifest);
  if (problems.isNotEmpty) {
    await staging.delete(recursive: true);
    return 'A staged restore was rejected: ${problems.join(' ')}';
  }

  final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
  final backupDir = Directory(p.join(supportDirectory.path, 'backups'));
  await backupDir.create(recursive: true);
  final current = databaseFileIn(supportDirectory);
  if (await current.exists()) {
    await current.copy(p.join(backupDir.path, 'pre-restore-$stamp.sqlite'));
  }
  for (final suffix in ['-wal', '-shm']) {
    final sidecar = File('${current.path}$suffix');
    if (await sidecar.exists()) await sidecar.delete();
  }
  if (await current.exists()) await current.delete();

  await stagedDb.rename(current.path);

  final stagingPdfs = Directory(p.join(staging.path, 'pdfs'));
  final vault = Directory(p.join(supportDirectory.path, 'vault'));
  await vault.create(recursive: true);
  if (await stagingPdfs.exists()) {
    await for (final entity in stagingPdfs.list()) {
      if (entity is File) {
        await entity.copy(p.join(vault.path, p.basename(entity.path)));
      }
    }
  }
  await staging.delete(recursive: true);
  return 'Backup restored from ${manifest.createdAtUtc}. '
      'The previous database was kept as pre-restore-$stamp.sqlite.';
}

/// V2-compatible history-only export. Never includes the source PDFs.
Future<File> exportHistoryJson({
  required AppDatabase database,
  required File destination,
}) async {
  final bills = await (database.select(
    database.bills,
  )..orderBy([(table) => OrderingTerm.desc(table.createdAtUtc)])).get();
  final payload = {
    'format': 'dcsmart-history',
    'version': 2,
    'exportedAtUtc': DateTime.now().toUtc().toIso8601String(),
    'bills': bills.map((bill) => jsonDecode(bill.snapshotJson)).toList(),
  };
  await destination.parent.create(recursive: true);
  await destination.writeAsString(
    const JsonEncoder.withIndent('  ').convert(payload),
    flush: true,
  );
  return destination;
}
