import 'dart:typed_data';

import 'vault_store.dart';

class WebVaultStore implements VaultStore {
  final Map<String, Uint8List> _cache = {};

  @override
  Future<void> savePdf(String sha256, Uint8List bytes) async {
    _cache[sha256] = bytes;
  }

  @override
  Future<Uint8List?> readPdf(String sha256) async => _cache[sha256];

  @override
  Future<Map<String, Uint8List>> listPdfs() async => {
    for (final entry in _cache.entries) '${entry.key}.pdf': entry.value,
  };
}

VaultStore createVaultStoreImpl(String supportPath) => WebVaultStore();
