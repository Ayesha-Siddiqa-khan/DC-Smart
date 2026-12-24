import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'database.dart';
import 'vault_store.dart';

class IoVaultStore implements VaultStore {
  IoVaultStore(this.vaultDirectory);

  final Directory vaultDirectory;

  @override
  Future<void> savePdf(String sha256, Uint8List bytes) async {
    await vaultDirectory.create(recursive: true);
    final file = File(p.join(vaultDirectory.path, '$sha256.pdf'));
    if (!await file.exists()) {
      await file.writeAsBytes(bytes, flush: true);
    }
  }

  @override
  Future<Uint8List?> readPdf(String sha256) async {
    final file = File(p.join(vaultDirectory.path, '$sha256.pdf'));
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<Map<String, Uint8List>> listPdfs() async {
    final out = <String, Uint8List>{};
    if (!await vaultDirectory.exists()) return out;
    await for (final entity in vaultDirectory.list()) {
      if (entity is File && entity.path.toLowerCase().endsWith('.pdf')) {
        out[p.basename(entity.path)] = await entity.readAsBytes();
      }
    }
    return out;
  }
}

VaultStore createVaultStoreImpl(String supportPath, AppDatabase? database) =>
    IoVaultStore(Directory(p.join(supportPath, 'vault')));
