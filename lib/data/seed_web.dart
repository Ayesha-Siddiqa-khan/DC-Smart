import 'vault_store.dart';

VaultStore vaultStoreFromArg(dynamic vaultOrDir) {
  if (vaultOrDir is VaultStore) return vaultOrDir;
  throw ArgumentError('A browser PDF vault is required.');
}
