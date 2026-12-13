import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/money.dart';
import '../features/gazette/domain/models.dart';
import '../features/search/domain/search_engine.dart';
import 'database.dart';
import 'seed_io.dart' if (dart.library.js_interop) 'seed_web.dart' as seed_env;

export 'seed_io.dart'
    if (dart.library.js_interop) 'seed_web.dart'
    show DirectoryAssetSource;

String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

String _chakCode(String circle, String area) {
  final pattern = RegExp(r'(\d{1,3})\s*[/\- ]?\s*([a-z])');
  for (final source in [circle, area]) {
    final match = pattern.firstMatch(SearchEngine.normalise(source));
    if (match != null) return '${match.group(1)}${match.group(2)}';
  }
  return '';
}

String buildSearchText({
  required int serial,
  required int pageNo,
  required String tehsil,
  required String town,
  required String revenueCircle,
  required String propertyArea,
  required String classification,
  required String location,
  required String squareNo,
  required String killaNo,
  required String khasraNo,
  required String dcRateRaw,
  required String unit,
  required String structureRateRaw,
  required bool conversionTag,
}) {
  final parts = [
    tehsil,
    town,
    revenueCircle,
    propertyArea,
    classification,
    location,
    squareNo.isEmpty ? '' : 'square $squareNo',
    killaNo.isEmpty ? '' : 'killa $killaNo',
    khasraNo.isEmpty ? '' : 'khasra $khasraNo',
    'sr $serial',
    'page $pageNo',
    dcRateRaw,
    unit,
    structureRateRaw,
    if (conversionTag) 'conversion fee',
  ];
  return SearchEngine.normalise(
    parts.where((part) => part.trim().isNotEmpty).join(' '),
  );
}

class SeedReport {
  const SeedReport({
    required this.documentId,
    required this.rows,
    required this.pages,
    required this.inserted,
  });

  final String documentId;
  final int rows;
  final int pages;
  final bool inserted;
}

/// Idempotent seed: verifies the bundled manifest against the bundled PDF,
/// validates every count, then loads pages and rates in one transaction.
class SeedService {
  SeedService(this._db, {required this.assets, required this.vaultDirectory});

  final AppDatabase _db;
  final AssetSource assets;
  final dynamic vaultDirectory;

  static const int expectedRows = 2334;
  static const int expectedPages = 253;

  Future<SeedReport> seedIfNeeded() async {
    final raw = await assets.loadString('assets/gazette/seed.json');
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    final document = decoded['document'] as Map<String, Object?>;
    final ratesJson = (decoded['rates'] as List).cast<Map<String, Object?>>();
    final pagesJson = (decoded['pages'] as List).cast<Map<String, Object?>>();

    final sha = document['sha256'] as String;
    final pdfBytes = await assets.loadBytes(
      'assets/gazette/Urban_Bahawalnagar_Chishtian_2026-27.pdf',
    );
    if (sha256Hex(pdfBytes) != sha) {
      throw StateError(
        'The bundled Gazette PDF does not match the seed manifest.',
      );
    }

    _validate(ratesJson, pagesJson);

    final existing = await (_db.select(
      _db.gazetteDocuments,
    )..where((table) => table.sha256.equals(sha))).getSingleOrNull();
    if (existing != null) {
      await _ensureActive(existing.id);
      return SeedReport(
        documentId: existing.id,
        rows: expectedRows,
        pages: expectedPages,
        inserted: false,
      );
    }

    final documentId = 'gaz-${sha.substring(0, 12)}';
    final importedAt = DateTime.now().toUtc().toIso8601String();

    await _db.transaction(() async {
      await _db
          .into(_db.gazetteDocuments)
          .insert(
            GazetteDocumentsCompanion.insert(
              id: documentId,
              sha256: sha,
              filename: document['filename'] as String,
              district: document['district'] as String,
              tehsil: document['tehsil'] as String,
              financialYear: document['financial_year'] as String,
              printedDate: Value(document['printed_date'] as String?),
              effectiveDate: Value(document['effective_date'] as String?),
              pageCount: (document['page_count'] as num).toInt(),
              byteLength: (document['byte_length'] as num).toInt(),
              state: 'approved',
              importedAtUtc: importedAt,
              approvedAtUtc: Value(importedAt),
              parserVersion: document['parser_version'] as String,
            ),
          );

      await _db.batch((batch) {
        batch.insertAll(
          _db.pages,
          pagesJson.map((page) {
            return PagesCompanion.insert(
              documentId: documentId,
              pageNo: (page['page_no'] as num).toInt(),
              pageText: page['text'] as String,
            );
          }).toList(),
        );
      });

      final rateRows = ratesJson.map((row) {
        final dcRateRaw = '${row['dc_rate_raw']}';
        final structureRaw = '${row['structure_rate_raw']}';
        final unit = Unit.parse('${row['unit']}');
        if (unit == null) {
          throw StateError(
            'Unknown unit for SR ${row['serial']}: ${row['unit']}',
          );
        }
        final dcRate = parsePkr(dcRateRaw);
        final structure = structureRaw.trim().isEmpty
            ? 0
            : parsePkr(structureRaw);
        final conversion =
            '${row['property_area']} ${row['classification']} ${row['location']}'
                .toLowerCase()
                .contains('conversion');
        final chak = _chakCode(
          '${row['revenue_circle']}',
          '${row['property_area']}',
        );
        return RatesCompanion.insert(
          documentId: documentId,
          serial: (row['serial'] as num).toInt(),
          pageNo: (row['page_no'] as num).toInt(),
          tehsil: '${row['tehsil']}',
          town: '${row['town']}',
          revenueCircle: '${row['revenue_circle']}',
          propertyArea: '${row['property_area']}',
          classification: '${row['classification']}',
          location: '${row['location']}',
          squareNo: Value('${row['square_no'] ?? ''}'),
          killaNo: Value('${row['killa_no'] ?? ''}'),
          khasraNo: Value('${row['khasra_no'] ?? ''}'),
          dcRateRaw: dcRateRaw,
          dcRatePkr: dcRate,
          unit: unit.label,
          structureRateRaw: structureRaw,
          structureRatePkr: structure,
          conversionTag: conversion ? 1 : 0,
          searchText: buildSearchText(
            serial: (row['serial'] as num).toInt(),
            pageNo: (row['page_no'] as num).toInt(),
            tehsil: '${row['tehsil']}',
            town: '${row['town']}',
            revenueCircle: '${row['revenue_circle']}',
            propertyArea: '${row['property_area']}',
            classification: '${row['classification']}',
            location: '${row['location']}',
            squareNo: '${row['square_no'] ?? ''}',
            killaNo: '${row['killa_no'] ?? ''}',
            khasraNo: '${row['khasra_no'] ?? ''}',
            dcRateRaw: dcRateRaw,
            unit: unit.label,
            structureRateRaw: structureRaw,
            conversionTag: conversion,
          ),
          chakCode: Value(chak),
        );
      }).toList();

      await _db.batch((batch) {
        batch.insertAll(_db.rates, rateRows);
      });

      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: 'active_document_id',
              valueJson: jsonEncode(documentId),
            ),
          );
    });

    final vault = seed_env.vaultStoreFromArg(vaultDirectory);
    await vault.savePdf(sha, Uint8List.fromList(pdfBytes));

    return SeedReport(
      documentId: documentId,
      rows: expectedRows,
      pages: expectedPages,
      inserted: true,
    );
  }

  void _validate(
    List<Map<String, Object?>> rates,
    List<Map<String, Object?>> pages,
  ) {
    if (rates.length != expectedRows) {
      throw StateError(
        'Seed has ${rates.length} rows, expected $expectedRows.',
      );
    }
    if (pages.length != expectedPages) {
      throw StateError(
        'Seed has ${pages.length} pages, expected $expectedPages.',
      );
    }
    final serials = rates.map((row) => (row['serial'] as num).toInt()).toList()
      ..sort();
    for (var index = 0; index < serials.length; index++) {
      if (serials[index] != index + 1) {
        throw StateError('Seed serials are not contiguous at ${index + 1}.');
      }
    }
  }

  Future<void> _ensureActive(String documentId) async {
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: 'active_document_id',
            valueJson: jsonEncode(documentId),
          ),
        );
  }
}

/// Narrow abstraction so the seed can run from Flutter assets and from tests.
abstract class AssetSource {
  Future<String> loadString(String key);
  Future<List<int>> loadBytes(String key);
}

/// Flutter bundled assets (offline, identical on every platform).
class FlutterAssetSource implements AssetSource {
  FlutterAssetSource();

  final _bundle = rootBundle;

  @override
  Future<String> loadString(String key) => _bundle.loadString(key);

  @override
  Future<List<int>> loadBytes(String key) async {
    final data = await _bundle.load(key);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
