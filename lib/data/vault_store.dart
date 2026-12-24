import 'dart:typed_data';

import 'database.dart';
import 'vault_store_io.dart'
    if (dart.library.js_interop) 'vault_store_web.dart'
    as impl;

abstract class VaultStore {
  Future<void> savePdf(String sha256, Uint8List bytes);
  Future<Uint8List?> readPdf(String sha256);
  Future<Map<String, Uint8List>> listPdfs();
}

VaultStore createVaultStore(String supportPath, {AppDatabase? database}) =>
    impl.createVaultStoreImpl(supportPath, database);
