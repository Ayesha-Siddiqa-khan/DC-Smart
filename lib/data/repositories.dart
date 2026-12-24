import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/money.dart';
import '../features/gazette/domain/models.dart';
import '../features/search/domain/search_engine.dart';
import 'database.dart' hide GazetteDocument;

RateRecord rateFromRow(Rate row) {
  return RateRecord(
    documentId: row.documentId,
    serial: row.serial,
    pageNo: row.pageNo,
    tehsil: row.tehsil,
    town: row.town,
    revenueCircle: row.revenueCircle,
    propertyArea: row.propertyArea,
    classification: row.classification,
    location: row.location,
    squareNo: row.squareNo,
    killaNo: row.killaNo,
    khasraNo: row.khasraNo,
    dcRateRaw: row.dcRateRaw,
    dcRatePkr: row.dcRatePkr,
    unit: Unit.parse(row.unit) ?? Unit.marla,
    structureRateRaw: row.structureRateRaw,
    structureRatePkr: row.structureRatePkr,
    conversionTag: row.conversionTag == 1,
    searchText: row.searchText,
    chakCode: row.chakCode,
  );
}

class RateRepository {
  RateRepository(this._db);

  final AppDatabase _db;
  List<RateRecord> _rows = const [];
  SearchEngine? _engine;
  GazetteDocument? _active;

  SearchEngine get engine {
    final value = _engine;
    if (value == null) {
      throw StateError('Rate library has not been loaded.');
    }
    return value;
  }

  List<RateRecord> get all => _rows;
  GazetteDocument? get activeDocument => _active;

  String? _defaultTown;
  String? get defaultTown => _defaultTown;
  Map<String, String> gazettes = const {};
  List<String> towns = const [];

  Future<void> saveDefaultTown(String? town) async {
    if (town != null && !towns.contains(town)) {
      throw ArgumentError('Choose a town in the active Gazette.');
    }
    await setSetting('default_town:${_active!.id}', town ?? '');
    _defaultTown = town;
  }

  Future<void> load({String? documentId}) async {
    final activeId = documentId ?? await setting('active_document_id');
    final documents = await (_db.select(
      _db.gazetteDocuments,
    )..where((d) => d.state.equals('approved'))).get();
    gazettes = {
      for (final d in documents)
        d.id: '${d.tehsil} · ${d.financialYear} · ${d.filename}',
    };
    if (documentId != null && !gazettes.containsKey(documentId)) {
      throw ArgumentError('Choose an approved Gazette.');
    }
    if (documents.isEmpty) {
      _rows = const [];
      _engine = SearchEngine(const []);
      _active = null;
      towns = const [];
      _defaultTown = null;
      return;
    }
    final selected = documents.firstWhere(
      (document) => document.id == activeId,
      orElse: () => documents.first,
    );
    final active = GazetteDocument(
      id: selected.id,
      sha256: selected.sha256,
      filename: selected.filename,
      district: selected.district,
      tehsil: selected.tehsil,
      financialYear: selected.financialYear,
      pageCount: selected.pageCount,
      byteLength: selected.byteLength,
      state: GazetteState.values.firstWhere(
        (state) => state.name == selected.state,
        orElse: () => GazetteState.approved,
      ),
      importedAtUtc: selected.importedAtUtc,
      parserVersion: selected.parserVersion,
      printedDate: selected.printedDate,
      effectiveDate: selected.effectiveDate,
      approvedAtUtc: selected.approvedAtUtc,
    );

    final rows =
        await (_db.select(_db.rates)
              ..where((table) => table.documentId.equals(selected.id))
              ..orderBy([(table) => OrderingTerm.asc(table.serial)]))
            .get();
    final saved = await setting('default_town:${selected.id}');
    if (documentId != null) await setSetting('active_document_id', selected.id);
    _active = active;
    _rows = rows.map(rateFromRow).toList(growable: false);
    towns = _rows.map((r) => r.town).where((t) => t.isNotEmpty).toSet().toList()
      ..sort();
    _defaultTown = towns.contains(saved) ? saved : null;
    _engine = SearchEngine(_rows)..prepare();
  }

  /// Removes every Gazette and the saved and recent rates that point into them.
  /// Billing history holds its own snapshots, so it is kept unless asked for.
  Future<void> clearData({bool includeBills = false}) async {
    await _db.transaction(() async {
      await _db.delete(_db.rates).go();
      await _db.delete(_db.pages).go();
      await _db.delete(_db.importIssues).go();
      await _db.delete(_db.gazetteDocuments).go();
      await _db.delete(_db.favourites).go();
      await _db.delete(_db.recents).go();
      if (includeBills) await _db.delete(_db.bills).go();
      await (_db.delete(_db.settings)..where(
            (s) =>
                s.key.equals('active_document_id') |
                s.key.equals('search_history') |
                s.key.like('default_town:%'),
          ))
          .go();
    });
    await load();
  }

  Future<String?> setting(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((table) => table.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.valueJson);
    return decoded is String ? decoded : '$decoded';
  }

  Future<void> setSetting(String key, Object? value) async {
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, valueJson: jsonEncode(value)),
        );
  }

  SearchResult search(
    SearchSpec spec, {
    required int offset,
    required int limit,
  }) => engine.search(spec, offset: offset, limit: limit);

  FacetOptions facets(SearchSpec spec) => engine.facets(spec);

  List<String> suggestions(SearchSpec spec, {int limit = 5}) =>
      engine.suggestions(spec, limit: limit);

  RateRecord? byKey(RateKey key) {
    for (final row in _rows) {
      if (row.documentId == key.documentId && row.serial == key.serial) {
        return row;
      }
    }
    return null;
  }

  List<RateRecord> related(RateRecord rate) => engine.related(rate);

  int? countFor(String facetKey) =>
      engine.facets(const SearchSpec()).counts[facetKey];

  Future<List<BillSnapshot>> history() async {
    final rows = await (_db.select(
      _db.bills,
    )..orderBy([(table) => OrderingTerm.desc(table.createdAtUtc)])).get();
    return rows.map(_snapshotFromRow).toList(growable: false);
  }

  BillSnapshot _snapshotFromRow(Bill row) =>
      BillingRepository.snapshotFromRow(row);
}

class BillingRepository {
  BillingRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  static BillSnapshot snapshotFromRow(Bill row) {
    final decoded = jsonDecode(row.snapshotJson) as Map<String, Object?>;
    final rateJson = decoded['rate'] as Map<String, Object?>;
    final rate = RateRecord.fromJson(row.documentId, rateJson);
    return BillSnapshot(
      id: row.id,
      documentId: row.documentId,
      serial: row.serial,
      pageNo: rate.pageNo,
      createdAtUtc: row.createdAtUtc,
      sessionId: row.sessionId,
      inputFingerprint: row.inputFingerprint,
      snapshotJson: row.snapshotJson,
      caseRef: row.caseRef,
      quantityDecimal: row.quantityDecimal,
      ruleRef: row.ruleRef,
      landPaisa: row.landPaisa,
      sourceHash: '${decoded['sourceHash'] ?? ''}',
      sourceFilename: '${decoded['sourceFilename'] ?? ''}',
      sourceYear: '${decoded['sourceYear'] ?? ''}',
      sourceDistrict: '${decoded['sourceDistrict'] ?? ''}',
      rate: rate,
      percentDecimal: row.pctDecimal,
      feePaisa: row.feePaisa,
      previousBillId: row.previousBillId,
    );
  }

  String fingerprint({
    required RateRecord rate,
    required String quantity,
    required String? percent,
    required String ruleRef,
    required String caseRef,
    required String sourceHash,
  }) {
    final canonical = [
      rate.documentId,
      rate.serial,
      quantity,
      percent ?? '',
      ruleRef.trim(),
      caseRef.trim(),
      sourceHash,
    ].join('|');
    return SearchEngine.compact(canonical);
  }

  Future<BillSnapshot> saveOrReuse(
    BillDraft draft, {
    required String sessionId,
    required String sourceHash,
    required String sourceFilename,
    required String sourceYear,
    String sourceDistrict = '',
  }) async {
    final quantityScaled = parseDecimal(draft.quantity);
    final percentText = (draft.percent ?? '').trim();
    final percentScaled = percentText.isEmpty
        ? null
        : parsePercent(percentText);
    final landPaisa = landValuePaisa(
      quantityScaled: quantityScaled,
      ratePkr: draft.rate.dcRatePkr,
    );
    final fee = percentScaled == null
        ? null
        : feePaisa(landPaisa: landPaisa, percentScaled: percentScaled);

    final quantity = canonicalDecimal(quantityScaled);
    final percent = percentScaled == null
        ? null
        : canonicalDecimal(percentScaled);
    final print = fingerprint(
      rate: draft.rate,
      quantity: quantity,
      percent: percent,
      ruleRef: draft.ruleRef,
      caseRef: draft.caseRef,
      sourceHash: sourceHash,
    );

    final existing =
        await (_db.select(_db.bills)..where(
              (table) =>
                  table.sessionId.equals(sessionId) &
                  table.inputFingerprint.equals(print),
            ))
            .getSingleOrNull();
    if (existing != null) return snapshotFromRow(existing);

    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final snapshot = {
      'version': 1,
      'rate': {...draft.rate.toJson(), 'searchText': draft.rate.searchText},
      'sourceHash': sourceHash,
      'sourceFilename': sourceFilename,
      'sourceYear': sourceYear,
      'sourceDistrict': sourceDistrict,
      'quantity': quantity,
      'percent': percent,
      'ruleRef': draft.ruleRef.trim(),
      'caseRef': draft.caseRef.trim(),
      'landPaisa': landPaisa.toInt(),
      'feePaisa': fee?.toInt(),
      'createdAtUtc': now,
    };

    await _db
        .into(_db.bills)
        .insert(
          BillsCompanion.insert(
            id: id,
            documentId: draft.rate.documentId,
            serial: draft.rate.serial,
            createdAtUtc: now,
            sessionId: sessionId,
            inputFingerprint: print,
            snapshotJson: jsonEncode(snapshot),
            caseRef: Value(draft.caseRef.trim()),
            quantityDecimal: quantity,
            pctDecimal: Value(percent),
            ruleRef: Value(draft.ruleRef.trim()),
            landPaisa: landPaisa.toInt(),
            feePaisa: Value(fee?.toInt()),
          ),
          mode: InsertMode.insertOrIgnore,
        );

    final saved =
        await (_db.select(_db.bills)..where(
              (table) =>
                  table.sessionId.equals(sessionId) &
                  table.inputFingerprint.equals(print),
            ))
            .getSingle();
    return snapshotFromRow(saved);
  }

  Future<BillSnapshot?> get(String id) async {
    final row = await (_db.select(
      _db.bills,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : snapshotFromRow(row);
  }

  Future<List<BillSnapshot>> search(String query) async {
    final rows = await (_db.select(
      _db.bills,
    )..orderBy([(table) => OrderingTerm.desc(table.createdAtUtc)])).get();
    final snapshots = rows.map(snapshotFromRow).toList();
    final text = SearchEngine.normalise(query);
    if (text.isEmpty) return snapshots;
    final tokens = text.split(' ').where((token) => token.isNotEmpty);
    return snapshots.where((snapshot) {
      final haystack = SearchEngine.normalise(
        [
          snapshot.caseRef,
          snapshot.rate.propertyArea,
          snapshot.rate.town,
          snapshot.rate.revenueCircle,
          snapshot.rate.location,
          snapshot.quantityDecimal,
          snapshot.percentDecimal ?? '',
          snapshot.landPaisa.toString(),
          snapshot.createdAtUtc,
          'sr ${snapshot.serial}',
          snapshot.ruleRef,
        ].join(' '),
      );
      return tokens.every(haystack.contains);
    }).toList();
  }

  Future<void> delete(String id) async {
    await (_db.delete(_db.bills)..where((table) => table.id.equals(id))).go();
  }
}

class SavedRepository {
  SavedRepository(this._db);

  final AppDatabase _db;

  Future<Set<RateKey>> keys() async {
    final rows = await _db.select(_db.favourites).get();
    return rows.map((row) => RateKey(row.documentId, row.serial)).toSet();
  }

  Future<bool> toggle(RateKey key) async {
    final existing =
        await (_db.select(_db.favourites)..where(
              (table) =>
                  table.documentId.equals(key.documentId) &
                  table.serial.equals(key.serial),
            ))
            .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.favourites)..where(
            (table) =>
                table.documentId.equals(key.documentId) &
                table.serial.equals(key.serial),
          ))
          .go();
      return false;
    }
    await _db
        .into(_db.favourites)
        .insert(
          FavouritesCompanion.insert(
            documentId: key.documentId,
            serial: key.serial,
            savedAtUtc: DateTime.now().toUtc().toIso8601String(),
          ),
        );
    return true;
  }

  Future<List<RateKey>> ordered() async {
    final rows = await (_db.select(
      _db.favourites,
    )..orderBy([(table) => OrderingTerm.desc(table.savedAtUtc)])).get();
    return rows.map((row) => RateKey(row.documentId, row.serial)).toList();
  }
}

class RecentRepository {
  RecentRepository(this._db);

  final AppDatabase _db;
  static const int maxEntries = 50;

  Future<void> record(RateKey key) async {
    await _db
        .into(_db.recents)
        .insertOnConflictUpdate(
          RecentsCompanion.insert(
            documentId: key.documentId,
            serial: key.serial,
            viewedAtUtc: DateTime.now().toUtc().toIso8601String(),
          ),
        );
    final rows = await (_db.select(
      _db.recents,
    )..orderBy([(table) => OrderingTerm.desc(table.viewedAtUtc)])).get();
    if (rows.length <= maxEntries) return;
    final keep = rows.take(maxEntries).map((row) => row.documentId).toSet();
    final keepKeys = rows
        .take(maxEntries)
        .map((row) => '${row.documentId}|${row.serial}')
        .toSet();
    for (final row in rows) {
      if (!keepKeys.contains('${row.documentId}|${row.serial}')) {
        await (_db.delete(_db.recents)..where(
              (table) =>
                  table.documentId.equals(row.documentId) &
                  table.serial.equals(row.serial),
            ))
            .go();
      }
    }
    keep.clear();
  }

  Future<List<RateKey>> ordered() async {
    final rows = await (_db.select(
      _db.recents,
    )..orderBy([(table) => OrderingTerm.desc(table.viewedAtUtc)])).get();
    return rows.map((row) => RateKey(row.documentId, row.serial)).toList();
  }
}

class PageHit {
  const PageHit(this.pageNo, this.snippet, this.text);
  final int pageNo;
  final String snippet;
  final String text;
}

class PageTextRepository {
  PageTextRepository(this._db);

  final AppDatabase _db;
  List<Page> _pages = const [];

  Future<void> load(String documentId) async {
    _pages =
        await (_db.select(_db.pages)
              ..where((table) => table.documentId.equals(documentId))
              ..orderBy([(table) => OrderingTerm.asc(table.pageNo)]))
            .get();
  }

  List<PageHit> search(String query) {
    final tokens = SearchEngine.normalise(
      query,
    ).split(' ').where((token) => token.isNotEmpty).toList();
    if (tokens.isEmpty) return const [];
    final hits = <PageHit>[];
    for (final page in _pages) {
      final text = page.pageText;
      final normal = SearchEngine.normalise(text);
      if (!tokens.every(normal.contains)) continue;
      final index = normal.indexOf(tokens.first);
      final start = index < 60 ? 0 : index - 60;
      final end = (index + 140).clamp(0, text.length);
      hits.add(
        PageHit(
          page.pageNo,
          text.substring(start, end).replaceAll('\n', ' '),
          text,
        ),
      );
    }
    return hits;
  }

  List<Page> get pages => _pages;
}
