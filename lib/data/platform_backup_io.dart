import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'backup.dart';
import 'database.dart';
import 'platform_backup.dart';

Future<String?> applyPendingRestoreAtStartupImpl(String supportPath) =>
    applyPendingRestore(Directory(supportPath));

Future<int?> databaseSizeBytesImpl(String supportPath) async {
  final file = databaseFileIn(Directory(supportPath));
  if (!await file.exists()) return null;
  return file.length();
}

Future<BackupDownload> buildBackupDownloadImpl({
  required AppDatabase database,
  required String supportPath,
  required String filename,
}) async {
  final dir = await getTemporaryDirectory();
  final tempPath = p.join(dir.path, filename);
  final result = await createBackup(
    database: database,
    supportDirectory: Directory(supportPath),
    vaultDirectory: Directory(p.join(supportPath, 'vault')),
    destinationPath: tempPath,
  );
  final bytes = await File(result.path).readAsBytes();
  await File(result.path).delete();
  return BackupDownload(
    bytes: Uint8List.fromList(bytes),
    entryCount: result.manifest.entries.length,
    filename: filename,
  );
}

Future<RestoreInspectionResult> inspectBackupBytesImpl(Uint8List bytes) async {
  final dir = await getTemporaryDirectory();
  final temp = File(
    p.join(
      dir.path,
      'inspect-${DateTime.now().microsecondsSinceEpoch}.dcbackup',
    ),
  );
  await temp.writeAsBytes(bytes, flush: true);
  try {
    final inspection = await inspectBackup(temp);
    return RestoreInspectionResult(
      valid: inspection.valid,
      summary: inspection.summary,
      problems: inspection.problems,
    );
  } finally {
    if (await temp.exists()) await temp.delete();
  }
}

Future<String> applyBackupBytesImpl({
  required AppDatabase database,
  required String supportPath,
  required Uint8List bytes,
}) async {
  final dir = await getTemporaryDirectory();
  final temp = File(
    p.join(dir.path, 'stage-${DateTime.now().microsecondsSinceEpoch}.dcbackup'),
  );
  await temp.writeAsBytes(bytes, flush: true);
  try {
    final summary = await stageRestore(temp, Directory(supportPath));
    return '$summary\n\nClose and reopen DC Smart to finish. '
        'Until then the current library remains active.';
  } finally {
    if (await temp.exists()) await temp.delete();
  }
}

Future<Uint8List> exportHistoryJsonBytesImpl(AppDatabase database) async {
  final dir = await getTemporaryDirectory();
  final temp = File(
    p.join(dir.path, 'history-${DateTime.now().microsecondsSinceEpoch}.json'),
  );
  await exportHistoryJson(database: database, destination: temp);
  final bytes = await temp.readAsBytes();
  await temp.delete();
  return Uint8List.fromList(bytes);
}
