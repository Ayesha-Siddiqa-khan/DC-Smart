import 'dart:typed_data';

import 'database.dart';
import 'platform_backup_io.dart'
    if (dart.library.js_interop) 'platform_backup_web.dart'
    as impl;

class AppBackupException implements Exception {
  const AppBackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BackupDownload {
  const BackupDownload({
    required this.bytes,
    required this.entryCount,
    required this.filename,
  });

  final Uint8List bytes;
  final int entryCount;
  final String filename;
}

class RestoreInspectionResult {
  const RestoreInspectionResult({
    required this.valid,
    required this.summary,
    required this.problems,
  });

  final bool valid;
  final String summary;
  final List<String> problems;
}

Future<String?> applyPendingRestoreAtStartup(String supportPath) =>
    impl.applyPendingRestoreAtStartupImpl(supportPath);

Future<int?> databaseSizeBytes(String supportPath) =>
    impl.databaseSizeBytesImpl(supportPath);

Future<BackupDownload> buildBackupDownload({
  required AppDatabase database,
  required String supportPath,
  required String filename,
}) => impl.buildBackupDownloadImpl(
  database: database,
  supportPath: supportPath,
  filename: filename,
);

Future<RestoreInspectionResult> inspectBackupBytes(Uint8List bytes) =>
    impl.inspectBackupBytesImpl(bytes);

Future<String> applyBackupBytes({
  required AppDatabase database,
  required String supportPath,
  required Uint8List bytes,
}) => impl.applyBackupBytesImpl(
  database: database,
  supportPath: supportPath,
  bytes: bytes,
);

Future<Uint8List> exportHistoryJsonBytes(AppDatabase database) =>
    impl.exportHistoryJsonBytesImpl(database);
