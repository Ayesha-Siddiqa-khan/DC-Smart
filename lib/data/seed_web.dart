import 'vault_store.dart';
import 'vault_store_web.dart';

VaultStore vaultStoreFromArg(dynamic vaultOrDir) {
  if (vaultOrDir is VaultStore) return vaultOrDir;
  return WebVaultStore();
}
