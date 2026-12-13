import 'dart:io';

import 'package:path/path.dart' as p;

import 'seed.dart';
import 'vault_store.dart';
import 'vault_store_io.dart';

/// Reads the same files straight from disk; used by repository tests.
class DirectoryAssetSource implements AssetSource {
  DirectoryAssetSource(this.root);
  final Directory root;

  @override
  Future<String> loadString(String key) => File(_path(key)).readAsString();

  @override
  Future<List<int>> loadBytes(String key) => File(_path(key)).readAsBytes();

  String _path(String key) => p.join(root.path, p.joinAll(key.split('/')));
}

VaultStore vaultStoreFromArg(dynamic vaultOrDir) {
  if (vaultOrDir is VaultStore) return vaultOrDir;
  if (vaultOrDir is Directory) return IoVaultStore(vaultOrDir);
  if (vaultOrDir is String) return createVaultStore(vaultOrDir);
  throw ArgumentError('Unsupported vault argument: $vaultOrDir');
}
