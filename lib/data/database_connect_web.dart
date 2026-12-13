import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

Future<String> getSupportPathImpl() async => 'browser:indexeddb';

QueryExecutor openExecutorForPath(String supportPath) {
  return DatabaseConnection.delayed(
    Future(() async {
      final result = await WasmDatabase.open(
        databaseName: 'dc_smart',
        sqlite3Uri: Uri.parse('sqlite3.wasm'),
        driftWorkerUri: Uri.parse('drift_worker.dart.js'),
      );
      return result.resolvedExecutor;
    }),
  );
}

QueryExecutor openMemoryExecutor() => openExecutorForPath('memory');
