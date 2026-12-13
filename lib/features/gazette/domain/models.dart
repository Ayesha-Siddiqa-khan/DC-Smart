import '../../../core/formatters.dart';

const Object _unset = Object();

enum Unit {
  marla('Marla'),
  sarsahi('Sarsahi'),
  kanal('Kanal'),
  acre('Acre');

  const Unit(this.label);
  final String label;

  static Unit? parse(String raw) {
    final value = raw.trim().toLowerCase();
    for (final unit in Unit.values) {
      if (unit.label.toLowerCase() == value) return unit;
    }
    return null;
  }
}

enum SearchTab { search, conversion }

enum SortMode { relevance, serialAsc, rateLow, rateHigh }

enum GazetteState { staging, textOnly, approved, archived, rejected }

class GazetteDocument {
  const GazetteDocument({
    required this.id,
    required this.sha256,
    required this.filename,
    required this.district,
    required this.tehsil,
    required this.financialYear,
    required this.pageCount,
    required this.byteLength,
    required this.state,
    required this.importedAtUtc,
    required this.parserVersion,
    this.printedDate,
    this.effectiveDate,
    this.approvedAtUtc,
  });

  final String id;
  final String sha256;
  final String filename;
  final String district;
  final String tehsil;
  final String financialYear;
  final int pageCount;
  final int byteLength;
  final GazetteState state;
  final String importedAtUtc;
  final String parserVersion;
  final String? printedDate;
  final String? effectiveDate;
  final String? approvedAtUtc;

  String get title => '$district $tehsil $financialYear';
  String get shortHash => Formatters.shortHash(sha256);

  Map<String, Object?> toJson() => {
    'id': id,
    'sha256': sha256,
    'filename': filename,
    'district': district,
    'tehsil': tehsil,
    'financialYear': financialYear,
    'pageCount': pageCount,
    'byteLength': byteLength,
    'state': state.name,
    'importedAtUtc': importedAtUtc,
    'parserVersion': parserVersion,
    'printedDate': printedDate,
    'effectiveDate': effectiveDate,
    'approvedAtUtc': approvedAtUtc,
  };
}

class RateKey {
  const RateKey(this.documentId, this.serial);
  final String documentId;
  final int serial;

  @override
  bool operator ==(Object other) =>
      other is RateKey &&
      other.documentId == documentId &&
      other.serial == serial;

  @override
  int get hashCode => Object.hash(documentId, serial);
}

/// One published row, exactly as printed. Raw strings are never rewritten and
/// numeric fields are parsed once, strictly.
class RateRecord {
  const RateRecord({
    required this.documentId,
    required this.serial,
    required this.pageNo,
    required this.tehsil,
    required this.town,
    required this.revenueCircle,
    required this.propertyArea,
    required this.classification,
    required this.location,
    required this.squareNo,
    required this.killaNo,
    required this.khasraNo,
    required this.dcRateRaw,
    required this.dcRatePkr,
    required this.unit,
    required this.structureRateRaw,
    required this.structureRatePkr,
    required this.conversionTag,
    required this.searchText,
    required this.chakCode,
  });

  final String documentId;
  final int serial;
  final int pageNo;
  final String tehsil;
  final String town;
  final String revenueCircle;
  final String propertyArea;
  final String classification;
  final String location;
  final String squareNo;
  final String killaNo;
  final String khasraNo;
  final String dcRateRaw;
  final int dcRatePkr;
  final Unit unit;
  final String structureRateRaw;
  final int structureRatePkr;
  final bool conversionTag;
  final String searchText;
  final String chakCode;

  RateKey get key => RateKey(documentId, serial);

  String get squareDisplay => Formatters.display(squareNo);
  String get killaDisplay => Formatters.display(killaNo);
  String get khasraDisplay => Formatters.display(khasraNo);

  String get identity => 'SR $serial / page $pageNo / ${unit.label}';

  String get summary =>
      '$town, $revenueCircle, $propertyArea, $classification, $location';

  Map<String, Object?> toJson() => {
    'documentId': documentId,
    'serial': serial,
    'pageNo': pageNo,
    'tehsil': tehsil,
    'town': town,
    'revenueCircle': revenueCircle,
    'propertyArea': propertyArea,
    'classification': classification,
    'location': location,
    'squareNo': squareNo,
    'killaNo': killaNo,
    'khasraNo': khasraNo,
    'dcRateRaw': dcRateRaw,
    'dcRatePkr': dcRatePkr,
    'unit': unit.label,
    'structureRateRaw': structureRateRaw,
    'structureRatePkr': structureRatePkr,
    'conversionTag': conversionTag,
    'chakCode': chakCode,
  };

  static RateRecord fromJson(String documentId, Map<String, Object?> json) {
    return RateRecord(
      documentId: documentId,
      serial: (json['serial'] as num).toInt(),
      pageNo: (json['pageNo'] as num).toInt(),
      tehsil: '${json['tehsil'] ?? ''}',
      town: '${json['town'] ?? ''}',
      revenueCircle: '${json['revenueCircle'] ?? ''}',
      propertyArea: '${json['propertyArea'] ?? ''}',
      classification: '${json['classification'] ?? ''}',
      location: '${json['location'] ?? ''}',
      squareNo: '${json['squareNo'] ?? ''}',
      killaNo: '${json['killaNo'] ?? ''}',
      khasraNo: '${json['khasraNo'] ?? ''}',
      dcRateRaw: '${json['dcRateRaw'] ?? ''}',
      dcRatePkr: (json['dcRatePkr'] as num?)?.toInt() ?? 0,
      unit: Unit.parse('${json['unit'] ?? ''}') ?? Unit.marla,
      structureRateRaw: '${json['structureRateRaw'] ?? ''}',
      structureRatePkr: (json['structureRatePkr'] as num?)?.toInt() ?? 0,
      conversionTag: json['conversionTag'] == true,
      searchText: '${json['searchText'] ?? ''}',
      chakCode: '${json['chakCode'] ?? ''}',
    );
  }
}

class SearchSpec {
  const SearchSpec({
    this.tab = SearchTab.search,
    this.text = '',
    this.town,
    this.circle,
    this.classification,
    this.location,
    this.unit,
    this.keyword,
    this.square = '',
    this.killa = '',
    this.khasra = '',
    this.serial,
    this.page,
    this.conversionOnly = false,
    this.sort = SortMode.relevance,
  });

  final SearchTab tab;
  final String text;
  final String? town;
  final String? circle;
  final String? classification;
  final String? location;
  final Unit? unit;
  final String? keyword;
  final String square;
  final String killa;
  final String khasra;
  final int? serial;
  final int? page;
  final bool conversionOnly;
  final SortMode sort;

  static const conversionKeyword = 'Conversion fees';
  static final conversionPhrase = RegExp(
    r'\bconversion[\s-]+fees?\b(?:\s+only\b)?',
    caseSensitive: false,
  );

  bool get isConversion =>
      tab == SearchTab.conversion ||
      conversionOnly ||
      keyword == conversionKeyword ||
      conversionPhrase.hasMatch(text);

  SearchSpec clearFilters({bool keepTown = false, String? defaultTown}) {
    return SearchSpec(
      tab: tab,
      text: text,
      town: keepTown ? (town ?? defaultTown) : defaultTown,
      sort: sort,
      conversionOnly: tab == SearchTab.conversion,
    );
  }

  SearchSpec copyWith({
    SearchTab? tab,
    String? text,
    Object? town = _unset,
    Object? circle = _unset,
    Object? classification = _unset,
    Object? location = _unset,
    Object? unit = _unset,
    Object? keyword = _unset,
    String? square,
    String? killa,
    String? khasra,
    Object? serial = _unset,
    Object? page = _unset,
    bool? conversionOnly,
    SortMode? sort,
  }) {
    return SearchSpec(
      tab: tab ?? this.tab,
      text: text ?? this.text,
      town: identical(town, _unset) ? this.town : town as String?,
      circle: identical(circle, _unset) ? this.circle : circle as String?,
      classification: identical(classification, _unset)
          ? this.classification
          : classification as String?,
      location: identical(location, _unset)
          ? this.location
          : location as String?,
      keyword: identical(keyword, _unset) ? this.keyword : keyword as String?,
      unit: identical(unit, _unset) ? this.unit : unit as Unit?,
      square: square ?? this.square,
      killa: killa ?? this.killa,
      khasra: khasra ?? this.khasra,
      serial: identical(serial, _unset) ? this.serial : serial as int?,
      page: identical(page, _unset) ? this.page : page as int?,
      conversionOnly: conversionOnly ?? this.conversionOnly,
      sort: sort ?? this.sort,
    );
  }
}

class FacetOptions {
  const FacetOptions({
    required this.towns,
    required this.circles,
    required this.classifications,
    required this.locations,
    required this.units,
    required this.counts,
  });

  final List<String> towns;
  final List<String> circles;
  final List<String> classifications;
  final List<String> locations;
  final List<Unit> units;
  final Map<String, int> counts;

  static const empty = FacetOptions(
    towns: [],
    circles: [],
    classifications: [],
    locations: [],
    units: [],
    counts: {},
  );
}

class SearchResult {
  const SearchResult({
    required this.rows,
    required this.total,
    required this.offset,
    required this.limit,
  });

  final List<RateRecord> rows;
  final int total;
  final int offset;
  final int limit;

  bool get hasMore => offset + rows.length < total;
}

class BillDraft {
  const BillDraft({
    required this.rate,
    required this.quantity,
    required this.caseRef,
    required this.ruleRef,
    this.percent,
  });

  final RateRecord rate;
  final String quantity;
  final String? percent;
  final String caseRef;
  final String ruleRef;
}

class BillSnapshot {
  const BillSnapshot({
    required this.id,
    required this.documentId,
    required this.serial,
    required this.pageNo,
    required this.createdAtUtc,
    required this.sessionId,
    required this.inputFingerprint,
    required this.snapshotJson,
    required this.caseRef,
    required this.quantityDecimal,
    required this.ruleRef,
    required this.landPaisa,
    required this.sourceHash,
    required this.sourceFilename,
    required this.sourceYear,
    this.sourceDistrict = '',
    required this.rate,
    this.percentDecimal,
    this.feePaisa,
    this.previousBillId,
  });

  final String id;
  final String documentId;
  final int serial;
  final int pageNo;
  final String createdAtUtc;
  final String sessionId;
  final String inputFingerprint;
  final String snapshotJson;
  final String caseRef;
  final String quantityDecimal;
  final String ruleRef;
  final int landPaisa;
  final String sourceHash;
  final String sourceFilename;
  final String sourceYear;
  final String sourceDistrict;
  final RateRecord rate;
  final String? percentDecimal;
  final int? feePaisa;
  final String? previousBillId;

  DateTime get createdAt => DateTime.parse(createdAtUtc).toUtc();
  bool get hasFee => percentDecimal != null && feePaisa != null;
  String get reference => caseRef.isEmpty ? '- ' : caseRef;
}

class ReportArtifact {
  const ReportArtifact({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final List<int> bytes;
  final String filename;
  final String mimeType;
}

class AppSettings {
  const AppSettings({this.themeMode = 'system', this.activeDocumentId});

  final String themeMode;
  final String? activeDocumentId;

  AppSettings copyWith({String? themeMode, String? activeDocumentId}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        activeDocumentId: activeDocumentId ?? this.activeDocumentId,
      );
}
