import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/money.dart';
import '../../../data/database.dart';
import '../../../data/seed.dart';
import '../../../data/vault_store.dart';
import '../domain/models.dart';
import 'gazette_table_parser.dart';
import 'pdf_text_extractor.dart';

class ImportIssueItem {
  const ImportIssueItem({
    required this.severity,
    required this.code,
    required this.message,
    this.pageNo,
    this.serial,
    this.rawValue,
  });

  /// 'error' blocks publication; 'warning' requires user review.
  final String severity;
  final String code;
  final String message;
  final int? pageNo;
  final int? serial;
  final String? rawValue;
}

class TextOnlyPdfResult {
  const TextOnlyPdfResult({
    required this.documentId,
    required this.sha256,
    required this.pageCount,
    required this.hasReadableText,
    required this.duplicate,
    required this.filename,
  });

  final String documentId;
  final String sha256;
  final int pageCount;
  final bool hasReadableText;
  final bool duplicate;
  final String filename;
}

class StructuredImportPreview {
  const StructuredImportPreview({
    required this.valid,
    required this.filename,
    required this.district,
    required this.tehsil,
    required this.financialYear,
    required this.pageCount,
    required this.rowCount,
    required this.sha256,
    required this.issues,
    required this.rawDocument,
    required this.rawRates,
    required this.rawPages,
  });

  final bool valid;
  final String filename;
  final String district;
  final String tehsil;
  final String financialYear;
  final int pageCount;
  final int rowCount;
  final String sha256;
  final List<ImportIssueItem> issues;
  final Map<String, Object?> rawDocument;
  final List<Map<String, Object?>> rawRates;
  final List<Map<String, Object?>> rawPages;

  int get errorCount =>
      issues.where((issue) => issue.severity == 'error').length;
  int get warningCount =>
      issues.where((issue) => issue.severity == 'warning').length;
}

class PublishedGazetteResult {
  const PublishedGazetteResult({
    required this.documentId,
    required this.rowsInserted,
    required this.pagesInserted,
    required this.issuesRecorded,
    required this.duplicate,
  });

  final String documentId;
  final int rowsInserted;
  final int pagesInserted;
  final int issuesRecorded;
  final bool duplicate;
}

/// Handles FR-17 (text-search-only PDF registration) and FR-18 (validated,
/// atomic structured Gazette versioning). Never mutates historical bills or
/// swaps the active rate library on validation failure.
class GazetteImportService {
  GazetteImportService(
    this._db, {
    required this.vaultStore,
    this.extractor = const PdfTextExtractor(),
  });

  final AppDatabase _db;
  final VaultStore vaultStore;
  final PdfTextExtractor extractor;

  static const String textOnlyParserVersion = 'dcsmart-pdf-text/1.0';
  static final RegExp _pkrPattern = RegExp(r'^\d{1,3}(,\d{3})*$|^\d+$');

  /// FR-17 (T25): Registers a local PDF for text search only. Deduplicates by
  /// SHA-256 and never changes the active rate document.
  Future<TextOnlyPdfResult> registerTextOnlyPdf({
    required Uint8List bytes,
    required String filename,
    String district = 'Unspecified',
    String tehsil = 'Unspecified',
    String financialYear = 'Text-only',
  }) async {
    if (!filename.toLowerCase().endsWith('.pdf')) {
      throw const FormatException('Only PDF files (.pdf) can be uploaded.');
    }
    if (!extractor.isValidPdfBytes(bytes)) {
      throw const FormatException(
        'The selected file is not a valid PDF (or exceeds the 100 MB limit).',
      );
    }

    final sha = sha256Hex(bytes);
    final existing = await (_db.select(
      _db.gazetteDocuments,
    )..where((table) => table.sha256.equals(sha))).getSingleOrNull();
    if (existing != null) {
      return TextOnlyPdfResult(
        documentId: existing.id,
        sha256: sha,
        pageCount: existing.pageCount,
        hasReadableText: true,
        duplicate: true,
        filename: existing.filename,
      );
    }

    final extracted = extractor.extract(bytes);
    final documentId = 'pdf-${sha.substring(0, 12)}';
    final now = DateTime.now().toUtc().toIso8601String();

    await vaultStore.savePdf(sha, bytes);

    await _db.transaction(() async {
      await _db
          .into(_db.gazetteDocuments)
          .insert(
            GazetteDocumentsCompanion.insert(
              id: documentId,
              sha256: sha,
              filename: filename,
              district: district,
              tehsil: tehsil,
              financialYear: financialYear,
              pageCount: extracted.pageCount,
              byteLength: bytes.length,
              state: 'text_only',
              importedAtUtc: now,
              parserVersion: textOnlyParserVersion,
            ),
          );

      await _db.batch((batch) {
        batch.insertAll(_db.pages, [
          for (var i = 0; i < extracted.pages.length; i++)
            PagesCompanion.insert(
              documentId: documentId,
              pageNo: i + 1,
              pageText: extracted.pages[i],
            ),
        ]);
      });

      if (!extracted.hasReadableText) {
        await _db
            .into(_db.importIssues)
            .insert(
              ImportIssuesCompanion.insert(
                documentId: documentId,
                severity: 'warning',
                code: 'needs_ocr',
                rawValue: Value(
                  'No readable text layer detected in $filename; '
                  'OCR or manual review is required before structured import.',
                ),
                createdAtUtc: now,
              ),
            );
      }
    });

    return TextOnlyPdfResult(
      documentId: documentId,
      sha256: sha,
      pageCount: extracted.pageCount,
      hasReadableText: extracted.hasReadableText,
      duplicate: false,
      filename: filename,
    );
  }

  /// FR-18 (direct PDF): Extracts structured Gazette table rows from a local
  /// PDF using [PdfTextExtractor] and [GazetteTableParser], returning the same
  /// validated [StructuredImportPreview] so the user reviews before publish.
  /// Never writes to the live database.
  Future<StructuredImportPreview> previewStructuredPdf({
    required Uint8List bytes,
    required String filename,
    GazetteTableParser parser = const GazetteTableParser(),
  }) async {
    if (!filename.toLowerCase().endsWith('.pdf')) {
      throw const FormatException('Only PDF files (.pdf) can be imported.');
    }
    if (!extractor.isValidPdfBytes(bytes)) {
      throw const FormatException(
        'The selected file is not a valid PDF (or exceeds the 100 MB limit).',
      );
    }

    final sha = sha256Hex(bytes);
    final extracted = extractor.extract(bytes);
    if (!extracted.hasReadableText) {
      return StructuredImportPreview(
        valid: false,
        filename: filename,
        district: '',
        tehsil: '',
        financialYear: '',
        pageCount: extracted.pageCount,
        rowCount: 0,
        sha256: sha,
        issues: const [
          ImportIssueItem(
            severity: 'error',
            code: 'needs_ocr',
            message:
                'No readable text layer found in this PDF. Upload as text-only '
                'or run OCR before attempting structured rate import.',
          ),
        ],
        rawDocument: const {},
        rawRates: const [],
        rawPages: const [],
      );
    }

    final table = parser.parsePages(extracted.pages);
    final payload = jsonEncode({
      'document': {
        'filename': filename,
        'sha256': sha,
        'district': table.detectedDistrict,
        'tehsil': table.detectedTehsil,
        'financial_year': table.detectedFinancialYear,
        'page_count': extracted.pageCount,
        'byte_length': bytes.length,
        'parser_version': 'dcsmart-pdf-table/1.0',
      },
      'pages': [
        for (var i = 0; i < extracted.pages.length; i++)
          {'page_no': i + 1, 'text': extracted.pages[i]},
      ],
      'rates': table.rows,
    });
    final preview = validateStructuredJson(payload, filename: filename);
    if (table.warnings.isEmpty) return preview;
    return StructuredImportPreview(
      valid: preview.valid,
      filename: preview.filename,
      district: preview.district,
      tehsil: preview.tehsil,
      financialYear: preview.financialYear,
      pageCount: preview.pageCount,
      rowCount: preview.rowCount,
      sha256: preview.sha256,
      issues: [
        ...preview.issues,
        for (final warning in table.warnings)
          ImportIssueItem(
            severity: 'warning',
            code: 'pdf_parse_warning',
            message: warning,
          ),
      ],
      rawDocument: preview.rawDocument,
      rawRates: preview.rawRates,
      rawPages: preview.rawPages,
    );
  }

  /// FR-18 (T26–T28): Validates a structured Gazette JSON package without
  /// touching the live database.
  StructuredImportPreview validateStructuredJson(
    String rawJson, {
    required String filename,
  }) {
    final issues = <ImportIssueItem>[];
    Map<String, Object?> root;
    try {
      root = jsonDecode(rawJson) as Map<String, Object?>;
    } catch (_) {
      return StructuredImportPreview(
        valid: false,
        filename: filename,
        district: '',
        tehsil: '',
        financialYear: '',
        pageCount: 0,
        rowCount: 0,
        sha256: sha256Hex(utf8.encode(rawJson)),
        issues: const [
          ImportIssueItem(
            severity: 'error',
            code: 'invalid_json',
            message: 'The import file is not valid JSON.',
          ),
        ],
        rawDocument: const {},
        rawRates: const [],
        rawPages: const [],
      );
    }

    final document =
        (root['document'] as Map?)?.cast<String, Object?>() ?? const {};
    final ratesList =
        (root['rates'] as List?)
            ?.whereType<Map<Object?, Object?>>()
            .map((item) => item.cast<String, Object?>())
            .toList() ??
        const <Map<String, Object?>>[];
    final pagesList =
        (root['pages'] as List?)
            ?.whereType<Map<Object?, Object?>>()
            .map((item) => item.cast<String, Object?>())
            .toList() ??
        const <Map<String, Object?>>[];

    final district = '${document['district'] ?? ''}'.trim();
    final tehsil = '${document['tehsil'] ?? ''}'.trim();
    final financialYear = '${document['financial_year'] ?? ''}'.trim();
    final sha = '${document['sha256'] ?? ''}'.trim().isEmpty
        ? sha256Hex(utf8.encode(rawJson))
        : '${document['sha256']}'.trim();
    final pageCount =
        (document['page_count'] as num?)?.toInt() ?? pagesList.length;

    if (district.isEmpty) {
      issues.add(
        const ImportIssueItem(
          severity: 'error',
          code: 'missing_district',
          message: 'Document metadata is missing district.',
        ),
      );
    }
    if (tehsil.isEmpty) {
      issues.add(
        const ImportIssueItem(
          severity: 'error',
          code: 'missing_tehsil',
          message: 'Document metadata is missing tehsil.',
        ),
      );
    }
    if (financialYear.isEmpty) {
      issues.add(
        const ImportIssueItem(
          severity: 'error',
          code: 'missing_financial_year',
          message: 'Document metadata is missing financial_year.',
        ),
      );
    }
    if (ratesList.isEmpty) {
      issues.add(
        const ImportIssueItem(
          severity: 'error',
          code: 'empty_rates',
          message: 'The import package contains no rate rows.',
        ),
      );
    }
    if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(sha)) {
      issues.add(
        ImportIssueItem(
          severity: 'error',
          code: 'invalid_sha256',
          message: 'Document SHA-256 must be 64 hex characters.',
          rawValue: sha,
        ),
      );
    }

    final seenSerials = <int>{};
    for (final row in ratesList) {
      final serial = (row['serial'] as num?)?.toInt();
      final pageNo = (row['page_no'] as num?)?.toInt();
      final dcRateRaw = '${row['dc_rate_raw'] ?? ''}'.trim();
      final unitRaw = '${row['unit'] ?? ''}'.trim();
      final area = '${row['property_area'] ?? ''}'.trim();

      if (serial == null || serial < 1) {
        issues.add(
          ImportIssueItem(
            severity: 'error',
            code: 'invalid_serial',
            message: 'Rate row has a missing or invalid serial number.',
            pageNo: pageNo,
            rawValue: '${row['serial']}',
          ),
        );
      } else if (!seenSerials.add(serial)) {
        issues.add(
          ImportIssueItem(
            severity: 'error',
            code: 'duplicate_serial',
            message: 'Duplicate serial number SR $serial.',
            serial: serial,
            pageNo: pageNo,
          ),
        );
      }

      if (pageNo == null || pageNo < 1) {
        issues.add(
          ImportIssueItem(
            severity: 'error',
            code: 'invalid_page',
            message: 'SR ${serial ?? '?'} has an invalid page number.',
            serial: serial,
            rawValue: '${row['page_no']}',
          ),
        );
      }

      if (area.isEmpty) {
        issues.add(
          ImportIssueItem(
            severity: 'error',
            code: 'missing_property_area',
            message: 'SR ${serial ?? '?'} has a blank property area.',
            serial: serial,
            pageNo: pageNo,
          ),
        );
      }

      if (!_pkrPattern.hasMatch(dcRateRaw)) {
        issues.add(
          ImportIssueItem(
            severity: 'error',
            code: 'invalid_rate',
            message: 'SR ${serial ?? '?'} has an invalid DC rate "$dcRateRaw".',
            serial: serial,
            pageNo: pageNo,
            rawValue: dcRateRaw,
          ),
        );
      }

      if (Unit.parse(unitRaw) == null) {
        issues.add(
          ImportIssueItem(
            severity: 'error',
            code: 'invalid_unit',
            message: 'SR ${serial ?? '?'} has an unknown unit "$unitRaw".',
            serial: serial,
            pageNo: pageNo,
            rawValue: unitRaw,
          ),
        );
      }

      final structureRaw = '${row['structure_rate_raw'] ?? ''}'.trim();
      if (structureRaw.isNotEmpty && !_pkrPattern.hasMatch(structureRaw)) {
        issues.add(
          ImportIssueItem(
            severity: 'warning',
            code: 'unusual_structure_rate',
            message:
                'SR ${serial ?? '?'} has a non-numeric structure rate "$structureRaw".',
            serial: serial,
            pageNo: pageNo,
            rawValue: structureRaw,
          ),
        );
      }
    }

    if (seenSerials.length == ratesList.length && ratesList.isNotEmpty) {
      final sorted = seenSerials.toList()..sort();
      for (var i = 0; i < sorted.length; i++) {
        if (sorted[i] != i + 1) {
          issues.add(
            ImportIssueItem(
              severity: 'error',
              code: 'non_contiguous_serial',
              message:
                  'Serial numbers are not contiguous: expected ${i + 1}, found ${sorted[i]}.',
              serial: sorted[i],
            ),
          );
          break;
        }
      }
    }

    final hasErrors = issues.any((issue) => issue.severity == 'error');
    return StructuredImportPreview(
      valid: !hasErrors,
      filename: '${document['filename'] ?? filename}',
      district: district,
      tehsil: tehsil,
      financialYear: financialYear,
      pageCount: pageCount,
      rowCount: ratesList.length,
      sha256: sha,
      issues: issues,
      rawDocument: document,
      rawRates: ratesList,
      rawPages: pagesList,
    );
  }

  /// FR-18 (T26–T28): Atomically publishes a validated preview as a new
  /// Gazette version. Never overwrites existing documents or billing history.
  Future<PublishedGazetteResult> publishStructuredPreview(
    StructuredImportPreview preview, {
    bool setActive = false,
    Uint8List? pdfBytes,
  }) async {
    if (!preview.valid) {
      throw StateError(
        'Cannot publish Gazette with ${preview.errorCount} validation error(s).',
      );
    }

    final existing = await (_db.select(
      _db.gazetteDocuments,
    )..where((table) => table.sha256.equals(preview.sha256))).getSingleOrNull();
    if (pdfBytes != null) {
      if (!extractor.isValidPdfBytes(pdfBytes) ||
          sha256Hex(pdfBytes) != preview.sha256) {
        throw const FormatException(
          'The PDF does not match the reviewed document.',
        );
      }
      await vaultStore.savePdf(preview.sha256, pdfBytes);
    }
    if (existing != null && existing.state != 'text_only') {
      if (setActive && existing.state == 'approved') {
        await _setActive(existing.id);
      }
      return PublishedGazetteResult(
        documentId: existing.id,
        rowsInserted: 0,
        pagesInserted: 0,
        issuesRecorded: 0,
        duplicate: true,
      );
    }

    final documentId = existing?.id ?? 'gaz-${preview.sha256.substring(0, 12)}';
    final now = DateTime.now().toUtc().toIso8601String();

    await _db.transaction(() async {
      if (existing != null) {
        await (_db.delete(
          _db.pages,
        )..where((p) => p.documentId.equals(documentId))).go();
      }
      final document = GazetteDocumentsCompanion.insert(
        id: documentId,
        sha256: preview.sha256,
        filename: preview.filename,
        district: preview.district,
        tehsil: preview.tehsil,
        financialYear: preview.financialYear,
        printedDate: Value(preview.rawDocument['printed_date'] as String?),
        effectiveDate: Value(preview.rawDocument['effective_date'] as String?),
        pageCount: preview.pageCount,
        byteLength: (preview.rawDocument['byte_length'] as num?)?.toInt() ?? 0,
        state: 'approved',
        importedAtUtc: now,
        approvedAtUtc: Value(now),
        parserVersion:
            '${preview.rawDocument['parser_version'] ?? 'dcsmart-structured/1.0'}',
      );
      if (existing == null) {
        await _db.into(_db.gazetteDocuments).insert(document);
      } else {
        await _db.update(_db.gazetteDocuments).replace(document);
      }

      if (preview.rawPages.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(_db.pages, [
            for (final page in preview.rawPages)
              PagesCompanion.insert(
                documentId: documentId,
                pageNo: (page['page_no'] as num).toInt(),
                pageText: '${page['text'] ?? ''}',
              ),
          ]);
        });
      }

      await _db.batch((batch) {
        batch.insertAll(_db.rates, [
          for (final row in preview.rawRates) _rateCompanion(documentId, row),
        ]);
      });

      for (final issue in preview.issues) {
        await _db
            .into(_db.importIssues)
            .insert(
              ImportIssuesCompanion.insert(
                documentId: documentId,
                pageNo: Value(issue.pageNo),
                serial: Value(issue.serial),
                severity: issue.severity,
                code: issue.code,
                rawValue: Value(issue.rawValue ?? issue.message),
                createdAtUtc: now,
              ),
            );
      }

      if (setActive) await _setActive(documentId);
    });

    return PublishedGazetteResult(
      documentId: documentId,
      rowsInserted: preview.rawRates.length,
      pagesInserted: preview.rawPages.length,
      issuesRecorded: preview.issues.length,
      duplicate: false,
    );
  }

  Future<void> _setActive(String id) async {
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: 'active_document_id',
            valueJson: jsonEncode(id),
          ),
        );
  }

  RatesCompanion _rateCompanion(String documentId, Map<String, Object?> row) {
    final serial = (row['serial'] as num).toInt();
    final pageNo = (row['page_no'] as num).toInt();
    final dcRateRaw = '${row['dc_rate_raw']}';
    final structureRaw = '${row['structure_rate_raw'] ?? ''}';
    final unit = Unit.parse('${row['unit']}')!;
    final conversion =
        '${row['property_area']} ${row['classification'] ?? ''} ${row['location'] ?? ''}'
            .toLowerCase()
            .contains('conversion');
    return RatesCompanion.insert(
      documentId: documentId,
      serial: serial,
      pageNo: pageNo,
      tehsil: '${row['tehsil'] ?? ''}',
      town: '${row['town'] ?? ''}',
      revenueCircle: '${row['revenue_circle'] ?? ''}',
      propertyArea: '${row['property_area']}',
      classification: '${row['classification'] ?? ''}',
      location: '${row['location'] ?? ''}',
      squareNo: Value('${row['square_no'] ?? ''}'),
      killaNo: Value('${row['killa_no'] ?? ''}'),
      khasraNo: Value('${row['khasra_no'] ?? ''}'),
      dcRateRaw: dcRateRaw,
      dcRatePkr: parsePkr(dcRateRaw),
      unit: unit.label,
      structureRateRaw: structureRaw,
      structureRatePkr: structureRaw.trim().isEmpty
          ? 0
          : parsePkr(structureRaw),
      conversionTag: conversion ? 1 : 0,
      searchText: buildSearchText(
        serial: serial,
        pageNo: pageNo,
        tehsil: '${row['tehsil'] ?? ''}',
        town: '${row['town'] ?? ''}',
        revenueCircle: '${row['revenue_circle'] ?? ''}',
        propertyArea: '${row['property_area']}',
        classification: '${row['classification'] ?? ''}',
        location: '${row['location'] ?? ''}',
        squareNo: '${row['square_no'] ?? ''}',
        killaNo: '${row['killa_no'] ?? ''}',
        khasraNo: '${row['khasra_no'] ?? ''}',
        dcRateRaw: dcRateRaw,
        unit: unit.label,
        structureRateRaw: structureRaw,
        conversionTag: conversion,
      ),
    );
  }
}
