import 'core/errors.dart';
import 'data/database.dart';
import 'data/platform_backup.dart';
import 'data/repositories.dart';
import 'data/seed.dart';
import 'data/vault_store.dart';

/// Everything the widget tree needs at launch, created once and injected with a
/// Riverpod override. Async work happens before the first frame, so screens do
/// not race the seed.
class Bootstrap {
  Bootstrap({
    required this.database,
    required this.rates,
    required this.billing,
    required this.saved,
    required this.recents,
    required this.pageText,
    required this.seedRows,
    required this.seedPages,
    required this.seedInserted,
    required this.restoreNotice,
    String? supportPath,
    dynamic supportDirectory,
    dynamic vaultDirectory,
  }) : supportPath =
           supportPath ?? (supportDirectory as dynamic).path as String,
       vaultStore = vaultDirectory is VaultStore
           ? vaultDirectory
           : createVaultStore(
               supportPath ?? (supportDirectory as dynamic).path as String,
             );

  final AppDatabase database;
  final RateRepository rates;
  final BillingRepository billing;
  final SavedRepository saved;
  final RecentRepository recents;
  final PageTextRepository pageText;
  final String supportPath;
  final VaultStore vaultStore;
  final int seedRows;
  final int seedPages;
  final bool seedInserted;
  final String? restoreNotice;

  String? get activeDocumentId => rates.activeDocument?.id;

  Future<void> close() async {
    await database.close();
  }
}

/// Runs before `runApp`. Any failure here surfaces as a readable startup error
/// instead of an empty-looking app that silently lost its data.
Future<Bootstrap> bootstrapApp() async {
  final supportPath = await getSupportPath();
  final restoreNotice = await applyPendingRestoreAtStartup(supportPath);
  final database = openAppDatabase(supportPath);
  await database.integrityCheck();

  final vault = createVaultStore(supportPath);
  final seed = await SeedService(
    database,
    assets: FlutterAssetSource(),
    vaultDirectory: vault,
  ).seedIfNeeded();

  final rates = RateRepository(database);
  await rates.load();

  final billing = BillingRepository(database);
  final saved = SavedRepository(database);
  final recents = RecentRepository(database);
  final pageText = PageTextRepository(database);
  final active = rates.activeDocument;
  if (active != null) {
    await pageText.load(active.id);
  }

  return Bootstrap(
    database: database,
    rates: rates,
    billing: billing,
    saved: saved,
    recents: recents,
    pageText: pageText,
    supportPath: supportPath,
    vaultDirectory: vault,
    seedRows: seed.rows,
    seedPages: seed.pages,
    seedInserted: seed.inserted,
    restoreNotice: restoreNotice,
  );
}

Future<String> describeStartupFailure(Object error) async {
  if (error is AppFailure) return error.message;
  return 'DC Smart could not start: $error';
}
