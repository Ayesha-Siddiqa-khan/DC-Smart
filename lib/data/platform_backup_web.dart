import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../core/app_info.dart';
import 'database.dart';
import 'platform_backup.dart';

String _sha256(List<int> bytes) => sha256.convert(bytes).toString();

Future<String?> applyPendingRestoreAtStartupImpl(String supportPath) async =>
    null;

Future<int?> databaseSizeBytesImpl(String supportPath) async => null;

Future<BackupDownload> buildBackupDownloadImpl({
  required AppDatabase database,
  required String supportPath,
  required String filename,
}) async {
  final docs = await database.select(database.gazetteDocuments).get();
  final pages = await database.select(database.pages).get();
  final rates = await database.select(database.rates).get();
  final bills = await database.select(database.bills).get();
  final favs = await database.select(database.favourites).get();
  final recents = await database.select(database.recents).get();
  final settings = await database.select(database.settings).get();
  final issues = await database.select(database.importIssues).get();

  final dump = {
    'documents': [
      for (final d in docs)
        {
          'id': d.id,
          'sha256': d.sha256,
          'filename': d.filename,
          'district': d.district,
          'tehsil': d.tehsil,
          'financialYear': d.financialYear,
          'printedDate': d.printedDate,
          'effectiveDate': d.effectiveDate,
          'pageCount': d.pageCount,
          'byteLength': d.byteLength,
          'state': d.state,
          'importedAtUtc': d.importedAtUtc,
          'approvedAtUtc': d.approvedAtUtc,
          'parserVersion': d.parserVersion,
        },
    ],
    'pages': [
      for (final p in pages)
        {
          'documentId': p.documentId,
          'pageNo': p.pageNo,
          'pageText': p.pageText,
        },
    ],
    'rates': [
      for (final r in rates)
        {
          'documentId': r.documentId,
          'serial': r.serial,
          'pageNo': r.pageNo,
          'tehsil': r.tehsil,
          'town': r.town,
          'revenueCircle': r.revenueCircle,
          'propertyArea': r.propertyArea,
          'classification': r.classification,
          'location': r.location,
          'squareNo': r.squareNo,
          'killaNo': r.killaNo,
          'khasraNo': r.khasraNo,
          'dcRateRaw': r.dcRateRaw,
          'dcRatePkr': r.dcRatePkr,
          'unit': r.unit,
          'structureRateRaw': r.structureRateRaw,
          'structureRatePkr': r.structureRatePkr,
          'conversionTag': r.conversionTag,
          'searchText': r.searchText,
          'chakCode': r.chakCode,
        },
    ],
    'bills': [
      for (final b in bills)
        {
          'id': b.id,
          'documentId': b.documentId,
          'serial': b.serial,
          'createdAtUtc': b.createdAtUtc,
          'sessionId': b.sessionId,
          'inputFingerprint': b.inputFingerprint,
          'snapshotJson': b.snapshotJson,
          'caseRef': b.caseRef,
          'quantityDecimal': b.quantityDecimal,
          'pctDecimal': b.pctDecimal,
          'ruleRef': b.ruleRef,
          'landPaisa': b.landPaisa,
          'feePaisa': b.feePaisa,
          'previousBillId': b.previousBillId,
        },
    ],
    'favourites': [
      for (final f in favs)
        {
          'documentId': f.documentId,
          'serial': f.serial,
          'savedAtUtc': f.savedAtUtc,
        },
    ],
    'recents': [
      for (final r in recents)
        {
          'documentId': r.documentId,
          'serial': r.serial,
          'viewedAtUtc': r.viewedAtUtc,
        },
    ],
    'settings': [
      for (final s in settings) {'key': s.key, 'valueJson': s.valueJson},
    ],
    'importIssues': [
      for (final i in issues)
        {
          'documentId': i.documentId,
          'pageNo': i.pageNo,
          'serial': i.serial,
          'severity': i.severity,
          'code': i.code,
          'rawValue': i.rawValue,
          'resolution': i.resolution,
          'createdAtUtc': i.createdAtUtc,
        },
    ],
  };

  final dumpBytes = utf8.encode(jsonEncode(dump));
  final manifest = {
    'format': 1,
    'webDump': true,
    'suffix': '.dcbackup',
    'createdAtUtc': DateTime.now().toUtc().toIso8601String(),
    'schemaVersion': database.schemaVersion,
    'appVersion': kAppVersion,
    'counts': {
      'documents': docs.length,
      'pages': pages.length,
      'rates': rates.length,
      'bills': bills.length,
      'favourites': favs.length,
      'recents': recents.length,
    },
    'entries': [
      {
        'name': 'database_dump.json',
        'size': dumpBytes.length,
        'sha256': _sha256(dumpBytes),
      },
    ],
  };
  final manifestBytes = utf8.encode(
    const JsonEncoder.withIndent('  ').convert(manifest),
  );
  final archive = Archive()
    ..addFile(ArchiveFile('database_dump.json', dumpBytes.length, dumpBytes))
    ..addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );
  return BackupDownload(
    bytes: Uint8List.fromList(ZipEncoder().encode(archive)),
    entryCount: 1,
    filename: filename,
  );
}

Future<RestoreInspectionResult> inspectBackupBytesImpl(Uint8List bytes) async {
  try {
    final archive = ZipDecoder().decodeBytes(bytes);
    final files = {
      for (final f in archive.files)
        if (f.isFile) f.name: f.content as List<int>,
    };
    final manifestBytes = files['manifest.json'];
    if (manifestBytes == null) {
      return const RestoreInspectionResult(
        valid: false,
        summary: 'manifest.json is missing.',
        problems: ['manifest.json is missing.'],
      );
    }
    final manifest =
        jsonDecode(utf8.decode(manifestBytes)) as Map<String, Object?>;
    if (manifest['format'] != 1) {
      return const RestoreInspectionResult(
        valid: false,
        summary: 'Unsupported backup format.',
        problems: ['Unsupported backup format.'],
      );
    }
    final dumpBytes = files['database_dump.json'];
    if (dumpBytes == null) {
      return const RestoreInspectionResult(
        valid: false,
        summary:
            'This native SQLite .dcbackup archive cannot be restored directly in browser storage; use a Web backup or history JSON.',
        problems: [
          'Native binary SQLite backup cannot replace browser IndexedDB directly.',
        ],
      );
    }
    final counts = (manifest['counts'] as Map?) ?? const {};
    return RestoreInspectionResult(
      valid: true,
      summary:
          'Created ${manifest['createdAtUtc']}, '
          '${counts['rates'] ?? 0} rates, ${counts['pages'] ?? 0} pages, '
          '${counts['bills'] ?? 0} saved worksheets.',
      problems: const [],
    );
  } catch (_) {
    return const RestoreInspectionResult(
      valid: false,
      summary: 'The selected file is not a readable backup archive.',
      problems: ['The selected file is not a readable backup archive.'],
    );
  }
}

Future<String> applyBackupBytesImpl({
  required AppDatabase database,
  required String supportPath,
  required Uint8List bytes,
}) async {
  final archive = ZipDecoder().decodeBytes(bytes);
  final dumpFile = archive.files.firstWhere(
    (f) => f.name == 'database_dump.json',
  );
  final dump =
      jsonDecode(utf8.decode(dumpFile.content as List<int>))
          as Map<String, Object?>;

  await database.transaction(() async {
    await database.delete(database.rates).go();
    await database.delete(database.pages).go();
    await database.delete(database.importIssues).go();
    await database.delete(database.gazetteDocuments).go();
    await database.delete(database.bills).go();
    await database.delete(database.favourites).go();
    await database.delete(database.recents).go();
    await database.delete(database.settings).go();

    final docs = (dump['documents'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    await database.batch((b) {
      b.insertAll(database.gazetteDocuments, [
        for (final d in docs)
          GazetteDocumentsCompanion.insert(
            id: '${d['id']}',
            sha256: '${d['sha256']}',
            filename: '${d['filename']}',
            district: '${d['district']}',
            tehsil: '${d['tehsil']}',
            financialYear: '${d['financialYear']}',
            printedDate: Value(d['printedDate'] as String?),
            effectiveDate: Value(d['effectiveDate'] as String?),
            pageCount: (d['pageCount'] as num).toInt(),
            byteLength: (d['byteLength'] as num).toInt(),
            state: '${d['state']}',
            importedAtUtc: '${d['importedAtUtc']}',
            approvedAtUtc: Value(d['approvedAtUtc'] as String?),
            parserVersion: '${d['parserVersion']}',
          ),
      ]);
    });

    final pages = (dump['pages'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    await database.batch((b) {
      b.insertAll(database.pages, [
        for (final p in pages)
          PagesCompanion.insert(
            documentId: '${p['documentId']}',
            pageNo: (p['pageNo'] as num).toInt(),
            pageText: '${p['pageText']}',
          ),
      ]);
    });

    final rates = (dump['rates'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    await database.batch((b) {
      b.insertAll(database.rates, [
        for (final r in rates)
          RatesCompanion.insert(
            documentId: '${r['documentId']}',
            serial: (r['serial'] as num).toInt(),
            pageNo: (r['pageNo'] as num).toInt(),
            tehsil: '${r['tehsil']}',
            town: '${r['town']}',
            revenueCircle: '${r['revenueCircle']}',
            propertyArea: '${r['propertyArea']}',
            classification: '${r['classification']}',
            location: '${r['location']}',
            squareNo: Value('${r['squareNo'] ?? ''}'),
            killaNo: Value('${r['killaNo'] ?? ''}'),
            khasraNo: Value('${r['khasraNo'] ?? ''}'),
            dcRateRaw: '${r['dcRateRaw']}',
            dcRatePkr: (r['dcRatePkr'] as num).toInt(),
            unit: '${r['unit']}',
            structureRateRaw: '${r['structureRateRaw']}',
            structureRatePkr: (r['structureRatePkr'] as num).toInt(),
            conversionTag: (r['conversionTag'] as num).toInt(),
            searchText: '${r['searchText']}',
            chakCode: Value('${r['chakCode'] ?? ''}'),
          ),
      ]);
    });

    final bills = (dump['bills'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    await database.batch((b) {
      b.insertAll(database.bills, [
        for (final bill in bills)
          BillsCompanion.insert(
            id: '${bill['id']}',
            documentId: '${bill['documentId']}',
            serial: (bill['serial'] as num).toInt(),
            createdAtUtc: '${bill['createdAtUtc']}',
            sessionId: '${bill['sessionId']}',
            inputFingerprint: '${bill['inputFingerprint']}',
            snapshotJson: '${bill['snapshotJson']}',
            caseRef: Value('${bill['caseRef'] ?? ''}'),
            quantityDecimal: '${bill['quantityDecimal']}',
            pctDecimal: Value(bill['pctDecimal'] as String?),
            ruleRef: Value('${bill['ruleRef'] ?? ''}'),
            landPaisa: (bill['landPaisa'] as num).toInt(),
            feePaisa: Value((bill['feePaisa'] as num?)?.toInt()),
            previousBillId: Value(bill['previousBillId'] as String?),
          ),
      ]);
    });

    final favs = (dump['favourites'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    await database.batch((b) {
      b.insertAll(database.favourites, [
        for (final f in favs)
          FavouritesCompanion.insert(
            documentId: '${f['documentId']}',
            serial: (f['serial'] as num).toInt(),
            savedAtUtc: '${f['savedAtUtc']}',
          ),
      ]);
    });

    final recents = (dump['recents'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    await database.batch((b) {
      b.insertAll(database.recents, [
        for (final r in recents)
          RecentsCompanion.insert(
            documentId: '${r['documentId']}',
            serial: (r['serial'] as num).toInt(),
            viewedAtUtc: '${r['viewedAtUtc']}',
          ),
      ]);
    });

    final settings = (dump['settings'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    await database.batch((b) {
      b.insertAll(database.settings, [
        for (final s in settings)
          SettingsCompanion.insert(
            key: '${s['key']}',
            valueJson: '${s['valueJson']}',
          ),
      ]);
    });
  });

  return 'Backup restored into browser storage. Reload the page to refresh active views.';
}

Future<Uint8List> exportHistoryJsonBytesImpl(AppDatabase database) async {
  final bills = await (database.select(
    database.bills,
  )..orderBy([(table) => OrderingTerm.desc(table.createdAtUtc)])).get();
  final payload = {
    'format': 'dcsmart-history',
    'version': 2,
    'exportedAtUtc': DateTime.now().toUtc().toIso8601String(),
    'bills': bills.map((bill) => jsonDecode(bill.snapshotJson)).toList(),
  };
  return Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent('  ').convert(payload)),
  );
}
