import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> getSupportPathImpl() async {
  final base = await getApplicationSupportDirectory();
  if (!await base.exists()) {
    await base.create(recursive: true);
  }
  return base.path;
}

QueryExecutor openExecutorForPath(String supportPath) {
  final file = File(p.join(supportPath, 'dcsmart.sqlite'));
  return NativeDatabase.createInBackground(file);
}

QueryExecutor openMemoryExecutor() => NativeDatabase.memory();
