import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';
import 'vault_store.dart';

class WebVaultStore implements VaultStore {
  WebVaultStore(this._db);
  final AppDatabase _db;

  @override
  Future<void> savePdf(String sha256, Uint8List bytes) async {
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: 'pdf:$sha256',
            valueJson: jsonEncode(base64Encode(bytes)),
          ),
        );
  }

  @override
  Future<Uint8List?> readPdf(String sha256) async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals('pdf:$sha256'))).getSingleOrNull();
    return row == null
        ? null
        : base64Decode(jsonDecode(row.valueJson) as String);
  }

  @override
  Future<Map<String, Uint8List>> listPdfs() async {
    final rows = await (_db.select(
      _db.settings,
    )..where((s) => s.key.like('pdf:%'))).get();
    return {
      for (final row in rows)
        '${row.key.substring(4)}.pdf': base64Decode(
          jsonDecode(row.valueJson) as String,
        ),
    };
  }
}

VaultStore createVaultStoreImpl(String supportPath, AppDatabase? database) =>
    WebVaultStore(database!);
