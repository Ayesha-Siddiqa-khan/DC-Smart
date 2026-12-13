import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'database_connect_io.dart'
    if (dart.library.js_interop) 'database_connect_web.dart'
    as db_connect;
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    GazetteDocuments,
    Pages,
    Rates,
    Favourites,
    Recents,
    Bills,
    Settings,
    ImportIssues,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS rates_facets ON rates '
        '(document_id, town, revenue_circle, classification, location, unit)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS rates_conversion ON rates (document_id, conversion_tag)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS rates_page ON rates (document_id, page_no)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS rates_serial ON rates (document_id, serial)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS bills_date ON bills (created_at_utc DESC)',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (!kIsWeb) {
        await customStatement('PRAGMA journal_mode = WAL');
        await customStatement('PRAGMA synchronous = NORMAL');
      }
    },
  );

  Future<void> integrityCheck() async {
    final result = await customSelect('PRAGMA integrity_check').get();
    final value = result.isEmpty ? '' : result.first.data.values.first;
    if ('$value'.toLowerCase() != 'ok') {
      throw StateError('Database integrity check failed: $value');
    }
  }

  Future<void> checkpoint() async {
    if (kIsWeb) return;
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
  }
}

/// Private application support path (`APPDATA` on Windows, app files on
/// Android, or `browser:indexeddb` on Web).
Future<String> getSupportPath() => db_connect.getSupportPathImpl();

/// Opens (or creates) the application database for [supportOrPath] (`String`
/// path or `dart:io` `Directory`).
AppDatabase openAppDatabase(dynamic supportOrPath) {
  final path = supportOrPath is String
      ? supportOrPath
      : (supportOrPath as dynamic).path as String;
  return AppDatabase(db_connect.openExecutorForPath(path));
}

/// Test/CI helper: in-memory database with the same schema and pragmas.
AppDatabase openMemoryDatabase() =>
    AppDatabase(db_connect.openMemoryExecutor());
