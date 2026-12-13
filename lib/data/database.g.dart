// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $GazetteDocumentsTable extends GazetteDocuments
    with TableInfo<$GazetteDocumentsTable, GazetteDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GazetteDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 64,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filenameMeta = const VerificationMeta(
    'filename',
  );
  @override
  late final GeneratedColumn<String> filename = GeneratedColumn<String>(
    'filename',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _districtMeta = const VerificationMeta(
    'district',
  );
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
    'district',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tehsilMeta = const VerificationMeta('tehsil');
  @override
  late final GeneratedColumn<String> tehsil = GeneratedColumn<String>(
    'tehsil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _financialYearMeta = const VerificationMeta(
    'financialYear',
  );
  @override
  late final GeneratedColumn<String> financialYear = GeneratedColumn<String>(
    'financial_year',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _printedDateMeta = const VerificationMeta(
    'printedDate',
  );
  @override
  late final GeneratedColumn<String> printedDate = GeneratedColumn<String>(
    'printed_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveDateMeta = const VerificationMeta(
    'effectiveDate',
  );
  @override
  late final GeneratedColumn<String> effectiveDate = GeneratedColumn<String>(
    'effective_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteLengthMeta = const VerificationMeta(
    'byteLength',
  );
  @override
  late final GeneratedColumn<int> byteLength = GeneratedColumn<int>(
    'byte_length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtUtcMeta = const VerificationMeta(
    'importedAtUtc',
  );
  @override
  late final GeneratedColumn<String> importedAtUtc = GeneratedColumn<String>(
    'imported_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _approvedAtUtcMeta = const VerificationMeta(
    'approvedAtUtc',
  );
  @override
  late final GeneratedColumn<String> approvedAtUtc = GeneratedColumn<String>(
    'approved_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parserVersionMeta = const VerificationMeta(
    'parserVersion',
  );
  @override
  late final GeneratedColumn<String> parserVersion = GeneratedColumn<String>(
    'parser_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sha256,
    filename,
    district,
    tehsil,
    financialYear,
    printedDate,
    effectiveDate,
    pageCount,
    byteLength,
    state,
    importedAtUtc,
    approvedAtUtc,
    parserVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gazette_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<GazetteDocument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('filename')) {
      context.handle(
        _filenameMeta,
        filename.isAcceptableOrUnknown(data['filename']!, _filenameMeta),
      );
    } else if (isInserting) {
      context.missing(_filenameMeta);
    }
    if (data.containsKey('district')) {
      context.handle(
        _districtMeta,
        district.isAcceptableOrUnknown(data['district']!, _districtMeta),
      );
    } else if (isInserting) {
      context.missing(_districtMeta);
    }
    if (data.containsKey('tehsil')) {
      context.handle(
        _tehsilMeta,
        tehsil.isAcceptableOrUnknown(data['tehsil']!, _tehsilMeta),
      );
    } else if (isInserting) {
      context.missing(_tehsilMeta);
    }
    if (data.containsKey('financial_year')) {
      context.handle(
        _financialYearMeta,
        financialYear.isAcceptableOrUnknown(
          data['financial_year']!,
          _financialYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_financialYearMeta);
    }
    if (data.containsKey('printed_date')) {
      context.handle(
        _printedDateMeta,
        printedDate.isAcceptableOrUnknown(
          data['printed_date']!,
          _printedDateMeta,
        ),
      );
    }
    if (data.containsKey('effective_date')) {
      context.handle(
        _effectiveDateMeta,
        effectiveDate.isAcceptableOrUnknown(
          data['effective_date']!,
          _effectiveDateMeta,
        ),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    } else if (isInserting) {
      context.missing(_pageCountMeta);
    }
    if (data.containsKey('byte_length')) {
      context.handle(
        _byteLengthMeta,
        byteLength.isAcceptableOrUnknown(data['byte_length']!, _byteLengthMeta),
      );
    } else if (isInserting) {
      context.missing(_byteLengthMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('imported_at_utc')) {
      context.handle(
        _importedAtUtcMeta,
        importedAtUtc.isAcceptableOrUnknown(
          data['imported_at_utc']!,
          _importedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_importedAtUtcMeta);
    }
    if (data.containsKey('approved_at_utc')) {
      context.handle(
        _approvedAtUtcMeta,
        approvedAtUtc.isAcceptableOrUnknown(
          data['approved_at_utc']!,
          _approvedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('parser_version')) {
      context.handle(
        _parserVersionMeta,
        parserVersion.isAcceptableOrUnknown(
          data['parser_version']!,
          _parserVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parserVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GazetteDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GazetteDocument(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      filename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filename'],
      )!,
      district: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district'],
      )!,
      tehsil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tehsil'],
      )!,
      financialYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}financial_year'],
      )!,
      printedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}printed_date'],
      ),
      effectiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_date'],
      ),
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      byteLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_length'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      importedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imported_at_utc'],
      )!,
      approvedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approved_at_utc'],
      ),
      parserVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parser_version'],
      )!,
    );
  }

  @override
  $GazetteDocumentsTable createAlias(String alias) {
    return $GazetteDocumentsTable(attachedDatabase, alias);
  }
}

class GazetteDocument extends DataClass implements Insertable<GazetteDocument> {
  final String id;
  final String sha256;
  final String filename;
  final String district;
  final String tehsil;
  final String financialYear;
  final String? printedDate;
  final String? effectiveDate;
  final int pageCount;
  final int byteLength;
  final String state;
  final String importedAtUtc;
  final String? approvedAtUtc;
  final String parserVersion;
  const GazetteDocument({
    required this.id,
    required this.sha256,
    required this.filename,
    required this.district,
    required this.tehsil,
    required this.financialYear,
    this.printedDate,
    this.effectiveDate,
    required this.pageCount,
    required this.byteLength,
    required this.state,
    required this.importedAtUtc,
    this.approvedAtUtc,
    required this.parserVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sha256'] = Variable<String>(sha256);
    map['filename'] = Variable<String>(filename);
    map['district'] = Variable<String>(district);
    map['tehsil'] = Variable<String>(tehsil);
    map['financial_year'] = Variable<String>(financialYear);
    if (!nullToAbsent || printedDate != null) {
      map['printed_date'] = Variable<String>(printedDate);
    }
    if (!nullToAbsent || effectiveDate != null) {
      map['effective_date'] = Variable<String>(effectiveDate);
    }
    map['page_count'] = Variable<int>(pageCount);
    map['byte_length'] = Variable<int>(byteLength);
    map['state'] = Variable<String>(state);
    map['imported_at_utc'] = Variable<String>(importedAtUtc);
    if (!nullToAbsent || approvedAtUtc != null) {
      map['approved_at_utc'] = Variable<String>(approvedAtUtc);
    }
    map['parser_version'] = Variable<String>(parserVersion);
    return map;
  }

  GazetteDocumentsCompanion toCompanion(bool nullToAbsent) {
    return GazetteDocumentsCompanion(
      id: Value(id),
      sha256: Value(sha256),
      filename: Value(filename),
      district: Value(district),
      tehsil: Value(tehsil),
      financialYear: Value(financialYear),
      printedDate: printedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(printedDate),
      effectiveDate: effectiveDate == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveDate),
      pageCount: Value(pageCount),
      byteLength: Value(byteLength),
      state: Value(state),
      importedAtUtc: Value(importedAtUtc),
      approvedAtUtc: approvedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedAtUtc),
      parserVersion: Value(parserVersion),
    );
  }

  factory GazetteDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GazetteDocument(
      id: serializer.fromJson<String>(json['id']),
      sha256: serializer.fromJson<String>(json['sha256']),
      filename: serializer.fromJson<String>(json['filename']),
      district: serializer.fromJson<String>(json['district']),
      tehsil: serializer.fromJson<String>(json['tehsil']),
      financialYear: serializer.fromJson<String>(json['financialYear']),
      printedDate: serializer.fromJson<String?>(json['printedDate']),
      effectiveDate: serializer.fromJson<String?>(json['effectiveDate']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      byteLength: serializer.fromJson<int>(json['byteLength']),
      state: serializer.fromJson<String>(json['state']),
      importedAtUtc: serializer.fromJson<String>(json['importedAtUtc']),
      approvedAtUtc: serializer.fromJson<String?>(json['approvedAtUtc']),
      parserVersion: serializer.fromJson<String>(json['parserVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sha256': serializer.toJson<String>(sha256),
      'filename': serializer.toJson<String>(filename),
      'district': serializer.toJson<String>(district),
      'tehsil': serializer.toJson<String>(tehsil),
      'financialYear': serializer.toJson<String>(financialYear),
      'printedDate': serializer.toJson<String?>(printedDate),
      'effectiveDate': serializer.toJson<String?>(effectiveDate),
      'pageCount': serializer.toJson<int>(pageCount),
      'byteLength': serializer.toJson<int>(byteLength),
      'state': serializer.toJson<String>(state),
      'importedAtUtc': serializer.toJson<String>(importedAtUtc),
      'approvedAtUtc': serializer.toJson<String?>(approvedAtUtc),
      'parserVersion': serializer.toJson<String>(parserVersion),
    };
  }

  GazetteDocument copyWith({
    String? id,
    String? sha256,
    String? filename,
    String? district,
    String? tehsil,
    String? financialYear,
    Value<String?> printedDate = const Value.absent(),
    Value<String?> effectiveDate = const Value.absent(),
    int? pageCount,
    int? byteLength,
    String? state,
    String? importedAtUtc,
    Value<String?> approvedAtUtc = const Value.absent(),
    String? parserVersion,
  }) => GazetteDocument(
    id: id ?? this.id,
    sha256: sha256 ?? this.sha256,
    filename: filename ?? this.filename,
    district: district ?? this.district,
    tehsil: tehsil ?? this.tehsil,
    financialYear: financialYear ?? this.financialYear,
    printedDate: printedDate.present ? printedDate.value : this.printedDate,
    effectiveDate: effectiveDate.present
        ? effectiveDate.value
        : this.effectiveDate,
    pageCount: pageCount ?? this.pageCount,
    byteLength: byteLength ?? this.byteLength,
    state: state ?? this.state,
    importedAtUtc: importedAtUtc ?? this.importedAtUtc,
    approvedAtUtc: approvedAtUtc.present
        ? approvedAtUtc.value
        : this.approvedAtUtc,
    parserVersion: parserVersion ?? this.parserVersion,
  );
  GazetteDocument copyWithCompanion(GazetteDocumentsCompanion data) {
    return GazetteDocument(
      id: data.id.present ? data.id.value : this.id,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      filename: data.filename.present ? data.filename.value : this.filename,
      district: data.district.present ? data.district.value : this.district,
      tehsil: data.tehsil.present ? data.tehsil.value : this.tehsil,
      financialYear: data.financialYear.present
          ? data.financialYear.value
          : this.financialYear,
      printedDate: data.printedDate.present
          ? data.printedDate.value
          : this.printedDate,
      effectiveDate: data.effectiveDate.present
          ? data.effectiveDate.value
          : this.effectiveDate,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      byteLength: data.byteLength.present
          ? data.byteLength.value
          : this.byteLength,
      state: data.state.present ? data.state.value : this.state,
      importedAtUtc: data.importedAtUtc.present
          ? data.importedAtUtc.value
          : this.importedAtUtc,
      approvedAtUtc: data.approvedAtUtc.present
          ? data.approvedAtUtc.value
          : this.approvedAtUtc,
      parserVersion: data.parserVersion.present
          ? data.parserVersion.value
          : this.parserVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GazetteDocument(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('filename: $filename, ')
          ..write('district: $district, ')
          ..write('tehsil: $tehsil, ')
          ..write('financialYear: $financialYear, ')
          ..write('printedDate: $printedDate, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('pageCount: $pageCount, ')
          ..write('byteLength: $byteLength, ')
          ..write('state: $state, ')
          ..write('importedAtUtc: $importedAtUtc, ')
          ..write('approvedAtUtc: $approvedAtUtc, ')
          ..write('parserVersion: $parserVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sha256,
    filename,
    district,
    tehsil,
    financialYear,
    printedDate,
    effectiveDate,
    pageCount,
    byteLength,
    state,
    importedAtUtc,
    approvedAtUtc,
    parserVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GazetteDocument &&
          other.id == this.id &&
          other.sha256 == this.sha256 &&
          other.filename == this.filename &&
          other.district == this.district &&
          other.tehsil == this.tehsil &&
          other.financialYear == this.financialYear &&
          other.printedDate == this.printedDate &&
          other.effectiveDate == this.effectiveDate &&
          other.pageCount == this.pageCount &&
          other.byteLength == this.byteLength &&
          other.state == this.state &&
          other.importedAtUtc == this.importedAtUtc &&
          other.approvedAtUtc == this.approvedAtUtc &&
          other.parserVersion == this.parserVersion);
}

class GazetteDocumentsCompanion extends UpdateCompanion<GazetteDocument> {
  final Value<String> id;
  final Value<String> sha256;
  final Value<String> filename;
  final Value<String> district;
  final Value<String> tehsil;
  final Value<String> financialYear;
  final Value<String?> printedDate;
  final Value<String?> effectiveDate;
  final Value<int> pageCount;
  final Value<int> byteLength;
  final Value<String> state;
  final Value<String> importedAtUtc;
  final Value<String?> approvedAtUtc;
  final Value<String> parserVersion;
  final Value<int> rowid;
  const GazetteDocumentsCompanion({
    this.id = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.filename = const Value.absent(),
    this.district = const Value.absent(),
    this.tehsil = const Value.absent(),
    this.financialYear = const Value.absent(),
    this.printedDate = const Value.absent(),
    this.effectiveDate = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.byteLength = const Value.absent(),
    this.state = const Value.absent(),
    this.importedAtUtc = const Value.absent(),
    this.approvedAtUtc = const Value.absent(),
    this.parserVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GazetteDocumentsCompanion.insert({
    required String id,
    required String sha256,
    required String filename,
    required String district,
    required String tehsil,
    required String financialYear,
    this.printedDate = const Value.absent(),
    this.effectiveDate = const Value.absent(),
    required int pageCount,
    required int byteLength,
    required String state,
    required String importedAtUtc,
    this.approvedAtUtc = const Value.absent(),
    required String parserVersion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sha256 = Value(sha256),
       filename = Value(filename),
       district = Value(district),
       tehsil = Value(tehsil),
       financialYear = Value(financialYear),
       pageCount = Value(pageCount),
       byteLength = Value(byteLength),
       state = Value(state),
       importedAtUtc = Value(importedAtUtc),
       parserVersion = Value(parserVersion);
  static Insertable<GazetteDocument> custom({
    Expression<String>? id,
    Expression<String>? sha256,
    Expression<String>? filename,
    Expression<String>? district,
    Expression<String>? tehsil,
    Expression<String>? financialYear,
    Expression<String>? printedDate,
    Expression<String>? effectiveDate,
    Expression<int>? pageCount,
    Expression<int>? byteLength,
    Expression<String>? state,
    Expression<String>? importedAtUtc,
    Expression<String>? approvedAtUtc,
    Expression<String>? parserVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sha256 != null) 'sha256': sha256,
      if (filename != null) 'filename': filename,
      if (district != null) 'district': district,
      if (tehsil != null) 'tehsil': tehsil,
      if (financialYear != null) 'financial_year': financialYear,
      if (printedDate != null) 'printed_date': printedDate,
      if (effectiveDate != null) 'effective_date': effectiveDate,
      if (pageCount != null) 'page_count': pageCount,
      if (byteLength != null) 'byte_length': byteLength,
      if (state != null) 'state': state,
      if (importedAtUtc != null) 'imported_at_utc': importedAtUtc,
      if (approvedAtUtc != null) 'approved_at_utc': approvedAtUtc,
      if (parserVersion != null) 'parser_version': parserVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GazetteDocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? sha256,
    Value<String>? filename,
    Value<String>? district,
    Value<String>? tehsil,
    Value<String>? financialYear,
    Value<String?>? printedDate,
    Value<String?>? effectiveDate,
    Value<int>? pageCount,
    Value<int>? byteLength,
    Value<String>? state,
    Value<String>? importedAtUtc,
    Value<String?>? approvedAtUtc,
    Value<String>? parserVersion,
    Value<int>? rowid,
  }) {
    return GazetteDocumentsCompanion(
      id: id ?? this.id,
      sha256: sha256 ?? this.sha256,
      filename: filename ?? this.filename,
      district: district ?? this.district,
      tehsil: tehsil ?? this.tehsil,
      financialYear: financialYear ?? this.financialYear,
      printedDate: printedDate ?? this.printedDate,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      pageCount: pageCount ?? this.pageCount,
      byteLength: byteLength ?? this.byteLength,
      state: state ?? this.state,
      importedAtUtc: importedAtUtc ?? this.importedAtUtc,
      approvedAtUtc: approvedAtUtc ?? this.approvedAtUtc,
      parserVersion: parserVersion ?? this.parserVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (filename.present) {
      map['filename'] = Variable<String>(filename.value);
    }
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    if (tehsil.present) {
      map['tehsil'] = Variable<String>(tehsil.value);
    }
    if (financialYear.present) {
      map['financial_year'] = Variable<String>(financialYear.value);
    }
    if (printedDate.present) {
      map['printed_date'] = Variable<String>(printedDate.value);
    }
    if (effectiveDate.present) {
      map['effective_date'] = Variable<String>(effectiveDate.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (byteLength.present) {
      map['byte_length'] = Variable<int>(byteLength.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (importedAtUtc.present) {
      map['imported_at_utc'] = Variable<String>(importedAtUtc.value);
    }
    if (approvedAtUtc.present) {
      map['approved_at_utc'] = Variable<String>(approvedAtUtc.value);
    }
    if (parserVersion.present) {
      map['parser_version'] = Variable<String>(parserVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GazetteDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('filename: $filename, ')
          ..write('district: $district, ')
          ..write('tehsil: $tehsil, ')
          ..write('financialYear: $financialYear, ')
          ..write('printedDate: $printedDate, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('pageCount: $pageCount, ')
          ..write('byteLength: $byteLength, ')
          ..write('state: $state, ')
          ..write('importedAtUtc: $importedAtUtc, ')
          ..write('approvedAtUtc: $approvedAtUtc, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagesTable extends Pages with TableInfo<$PagesTable, Page> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gazette_documents (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _pageNoMeta = const VerificationMeta('pageNo');
  @override
  late final GeneratedColumn<int> pageNo = GeneratedColumn<int>(
    'page_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageTextMeta = const VerificationMeta(
    'pageText',
  );
  @override
  late final GeneratedColumn<String> pageText = GeneratedColumn<String>(
    'page_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [documentId, pageNo, pageText];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Page> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('page_no')) {
      context.handle(
        _pageNoMeta,
        pageNo.isAcceptableOrUnknown(data['page_no']!, _pageNoMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNoMeta);
    }
    if (data.containsKey('page_text')) {
      context.handle(
        _pageTextMeta,
        pageText.isAcceptableOrUnknown(data['page_text']!, _pageTextMeta),
      );
    } else if (isInserting) {
      context.missing(_pageTextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId, pageNo};
  @override
  Page map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Page(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      pageNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_no'],
      )!,
      pageText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_text'],
      )!,
    );
  }

  @override
  $PagesTable createAlias(String alias) {
    return $PagesTable(attachedDatabase, alias);
  }
}

class Page extends DataClass implements Insertable<Page> {
  final String documentId;
  final int pageNo;
  final String pageText;
  const Page({
    required this.documentId,
    required this.pageNo,
    required this.pageText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<String>(documentId);
    map['page_no'] = Variable<int>(pageNo);
    map['page_text'] = Variable<String>(pageText);
    return map;
  }

  PagesCompanion toCompanion(bool nullToAbsent) {
    return PagesCompanion(
      documentId: Value(documentId),
      pageNo: Value(pageNo),
      pageText: Value(pageText),
    );
  }

  factory Page.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Page(
      documentId: serializer.fromJson<String>(json['documentId']),
      pageNo: serializer.fromJson<int>(json['pageNo']),
      pageText: serializer.fromJson<String>(json['pageText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<String>(documentId),
      'pageNo': serializer.toJson<int>(pageNo),
      'pageText': serializer.toJson<String>(pageText),
    };
  }

  Page copyWith({String? documentId, int? pageNo, String? pageText}) => Page(
    documentId: documentId ?? this.documentId,
    pageNo: pageNo ?? this.pageNo,
    pageText: pageText ?? this.pageText,
  );
  Page copyWithCompanion(PagesCompanion data) {
    return Page(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      pageNo: data.pageNo.present ? data.pageNo.value : this.pageNo,
      pageText: data.pageText.present ? data.pageText.value : this.pageText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Page(')
          ..write('documentId: $documentId, ')
          ..write('pageNo: $pageNo, ')
          ..write('pageText: $pageText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(documentId, pageNo, pageText);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Page &&
          other.documentId == this.documentId &&
          other.pageNo == this.pageNo &&
          other.pageText == this.pageText);
}

class PagesCompanion extends UpdateCompanion<Page> {
  final Value<String> documentId;
  final Value<int> pageNo;
  final Value<String> pageText;
  final Value<int> rowid;
  const PagesCompanion({
    this.documentId = const Value.absent(),
    this.pageNo = const Value.absent(),
    this.pageText = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagesCompanion.insert({
    required String documentId,
    required int pageNo,
    required String pageText,
    this.rowid = const Value.absent(),
  }) : documentId = Value(documentId),
       pageNo = Value(pageNo),
       pageText = Value(pageText);
  static Insertable<Page> custom({
    Expression<String>? documentId,
    Expression<int>? pageNo,
    Expression<String>? pageText,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (pageNo != null) 'page_no': pageNo,
      if (pageText != null) 'page_text': pageText,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagesCompanion copyWith({
    Value<String>? documentId,
    Value<int>? pageNo,
    Value<String>? pageText,
    Value<int>? rowid,
  }) {
    return PagesCompanion(
      documentId: documentId ?? this.documentId,
      pageNo: pageNo ?? this.pageNo,
      pageText: pageText ?? this.pageText,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (pageNo.present) {
      map['page_no'] = Variable<int>(pageNo.value);
    }
    if (pageText.present) {
      map['page_text'] = Variable<String>(pageText.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagesCompanion(')
          ..write('documentId: $documentId, ')
          ..write('pageNo: $pageNo, ')
          ..write('pageText: $pageText, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RatesTable extends Rates with TableInfo<$RatesTable, Rate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gazette_documents (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<int> serial = GeneratedColumn<int>(
    'serial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageNoMeta = const VerificationMeta('pageNo');
  @override
  late final GeneratedColumn<int> pageNo = GeneratedColumn<int>(
    'page_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tehsilMeta = const VerificationMeta('tehsil');
  @override
  late final GeneratedColumn<String> tehsil = GeneratedColumn<String>(
    'tehsil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _townMeta = const VerificationMeta('town');
  @override
  late final GeneratedColumn<String> town = GeneratedColumn<String>(
    'town',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revenueCircleMeta = const VerificationMeta(
    'revenueCircle',
  );
  @override
  late final GeneratedColumn<String> revenueCircle = GeneratedColumn<String>(
    'revenue_circle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propertyAreaMeta = const VerificationMeta(
    'propertyArea',
  );
  @override
  late final GeneratedColumn<String> propertyArea = GeneratedColumn<String>(
    'property_area',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classificationMeta = const VerificationMeta(
    'classification',
  );
  @override
  late final GeneratedColumn<String> classification = GeneratedColumn<String>(
    'classification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _squareNoMeta = const VerificationMeta(
    'squareNo',
  );
  @override
  late final GeneratedColumn<String> squareNo = GeneratedColumn<String>(
    'square_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _killaNoMeta = const VerificationMeta(
    'killaNo',
  );
  @override
  late final GeneratedColumn<String> killaNo = GeneratedColumn<String>(
    'killa_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _khasraNoMeta = const VerificationMeta(
    'khasraNo',
  );
  @override
  late final GeneratedColumn<String> khasraNo = GeneratedColumn<String>(
    'khasra_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dcRateRawMeta = const VerificationMeta(
    'dcRateRaw',
  );
  @override
  late final GeneratedColumn<String> dcRateRaw = GeneratedColumn<String>(
    'dc_rate_raw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dcRatePkrMeta = const VerificationMeta(
    'dcRatePkr',
  );
  @override
  late final GeneratedColumn<int> dcRatePkr = GeneratedColumn<int>(
    'dc_rate_pkr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _structureRateRawMeta = const VerificationMeta(
    'structureRateRaw',
  );
  @override
  late final GeneratedColumn<String> structureRateRaw = GeneratedColumn<String>(
    'structure_rate_raw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _structureRatePkrMeta = const VerificationMeta(
    'structureRatePkr',
  );
  @override
  late final GeneratedColumn<int> structureRatePkr = GeneratedColumn<int>(
    'structure_rate_pkr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversionTagMeta = const VerificationMeta(
    'conversionTag',
  );
  @override
  late final GeneratedColumn<int> conversionTag = GeneratedColumn<int>(
    'conversion_tag',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chakCodeMeta = const VerificationMeta(
    'chakCode',
  );
  @override
  late final GeneratedColumn<String> chakCode = GeneratedColumn<String>(
    'chak_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    serial,
    pageNo,
    tehsil,
    town,
    revenueCircle,
    propertyArea,
    classification,
    location,
    squareNo,
    killaNo,
    khasraNo,
    dcRateRaw,
    dcRatePkr,
    unit,
    structureRateRaw,
    structureRatePkr,
    conversionTag,
    searchText,
    chakCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    } else if (isInserting) {
      context.missing(_serialMeta);
    }
    if (data.containsKey('page_no')) {
      context.handle(
        _pageNoMeta,
        pageNo.isAcceptableOrUnknown(data['page_no']!, _pageNoMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNoMeta);
    }
    if (data.containsKey('tehsil')) {
      context.handle(
        _tehsilMeta,
        tehsil.isAcceptableOrUnknown(data['tehsil']!, _tehsilMeta),
      );
    } else if (isInserting) {
      context.missing(_tehsilMeta);
    }
    if (data.containsKey('town')) {
      context.handle(
        _townMeta,
        town.isAcceptableOrUnknown(data['town']!, _townMeta),
      );
    } else if (isInserting) {
      context.missing(_townMeta);
    }
    if (data.containsKey('revenue_circle')) {
      context.handle(
        _revenueCircleMeta,
        revenueCircle.isAcceptableOrUnknown(
          data['revenue_circle']!,
          _revenueCircleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revenueCircleMeta);
    }
    if (data.containsKey('property_area')) {
      context.handle(
        _propertyAreaMeta,
        propertyArea.isAcceptableOrUnknown(
          data['property_area']!,
          _propertyAreaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_propertyAreaMeta);
    }
    if (data.containsKey('classification')) {
      context.handle(
        _classificationMeta,
        classification.isAcceptableOrUnknown(
          data['classification']!,
          _classificationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_classificationMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('square_no')) {
      context.handle(
        _squareNoMeta,
        squareNo.isAcceptableOrUnknown(data['square_no']!, _squareNoMeta),
      );
    }
    if (data.containsKey('killa_no')) {
      context.handle(
        _killaNoMeta,
        killaNo.isAcceptableOrUnknown(data['killa_no']!, _killaNoMeta),
      );
    }
    if (data.containsKey('khasra_no')) {
      context.handle(
        _khasraNoMeta,
        khasraNo.isAcceptableOrUnknown(data['khasra_no']!, _khasraNoMeta),
      );
    }
    if (data.containsKey('dc_rate_raw')) {
      context.handle(
        _dcRateRawMeta,
        dcRateRaw.isAcceptableOrUnknown(data['dc_rate_raw']!, _dcRateRawMeta),
      );
    } else if (isInserting) {
      context.missing(_dcRateRawMeta);
    }
    if (data.containsKey('dc_rate_pkr')) {
      context.handle(
        _dcRatePkrMeta,
        dcRatePkr.isAcceptableOrUnknown(data['dc_rate_pkr']!, _dcRatePkrMeta),
      );
    } else if (isInserting) {
      context.missing(_dcRatePkrMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('structure_rate_raw')) {
      context.handle(
        _structureRateRawMeta,
        structureRateRaw.isAcceptableOrUnknown(
          data['structure_rate_raw']!,
          _structureRateRawMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_structureRateRawMeta);
    }
    if (data.containsKey('structure_rate_pkr')) {
      context.handle(
        _structureRatePkrMeta,
        structureRatePkr.isAcceptableOrUnknown(
          data['structure_rate_pkr']!,
          _structureRatePkrMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_structureRatePkrMeta);
    }
    if (data.containsKey('conversion_tag')) {
      context.handle(
        _conversionTagMeta,
        conversionTag.isAcceptableOrUnknown(
          data['conversion_tag']!,
          _conversionTagMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversionTagMeta);
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    } else if (isInserting) {
      context.missing(_searchTextMeta);
    }
    if (data.containsKey('chak_code')) {
      context.handle(
        _chakCodeMeta,
        chakCode.isAcceptableOrUnknown(data['chak_code']!, _chakCodeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {documentId, serial},
  ];
  @override
  Rate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial'],
      )!,
      pageNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_no'],
      )!,
      tehsil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tehsil'],
      )!,
      town: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}town'],
      )!,
      revenueCircle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revenue_circle'],
      )!,
      propertyArea: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}property_area'],
      )!,
      classification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      squareNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}square_no'],
      )!,
      killaNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}killa_no'],
      )!,
      khasraNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}khasra_no'],
      )!,
      dcRateRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dc_rate_raw'],
      )!,
      dcRatePkr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dc_rate_pkr'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      structureRateRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}structure_rate_raw'],
      )!,
      structureRatePkr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}structure_rate_pkr'],
      )!,
      conversionTag: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conversion_tag'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      chakCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chak_code'],
      )!,
    );
  }

  @override
  $RatesTable createAlias(String alias) {
    return $RatesTable(attachedDatabase, alias);
  }
}

class Rate extends DataClass implements Insertable<Rate> {
  final int id;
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
  final String unit;
  final String structureRateRaw;
  final int structureRatePkr;
  final int conversionTag;
  final String searchText;
  final String chakCode;
  const Rate({
    required this.id,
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
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<String>(documentId);
    map['serial'] = Variable<int>(serial);
    map['page_no'] = Variable<int>(pageNo);
    map['tehsil'] = Variable<String>(tehsil);
    map['town'] = Variable<String>(town);
    map['revenue_circle'] = Variable<String>(revenueCircle);
    map['property_area'] = Variable<String>(propertyArea);
    map['classification'] = Variable<String>(classification);
    map['location'] = Variable<String>(location);
    map['square_no'] = Variable<String>(squareNo);
    map['killa_no'] = Variable<String>(killaNo);
    map['khasra_no'] = Variable<String>(khasraNo);
    map['dc_rate_raw'] = Variable<String>(dcRateRaw);
    map['dc_rate_pkr'] = Variable<int>(dcRatePkr);
    map['unit'] = Variable<String>(unit);
    map['structure_rate_raw'] = Variable<String>(structureRateRaw);
    map['structure_rate_pkr'] = Variable<int>(structureRatePkr);
    map['conversion_tag'] = Variable<int>(conversionTag);
    map['search_text'] = Variable<String>(searchText);
    map['chak_code'] = Variable<String>(chakCode);
    return map;
  }

  RatesCompanion toCompanion(bool nullToAbsent) {
    return RatesCompanion(
      id: Value(id),
      documentId: Value(documentId),
      serial: Value(serial),
      pageNo: Value(pageNo),
      tehsil: Value(tehsil),
      town: Value(town),
      revenueCircle: Value(revenueCircle),
      propertyArea: Value(propertyArea),
      classification: Value(classification),
      location: Value(location),
      squareNo: Value(squareNo),
      killaNo: Value(killaNo),
      khasraNo: Value(khasraNo),
      dcRateRaw: Value(dcRateRaw),
      dcRatePkr: Value(dcRatePkr),
      unit: Value(unit),
      structureRateRaw: Value(structureRateRaw),
      structureRatePkr: Value(structureRatePkr),
      conversionTag: Value(conversionTag),
      searchText: Value(searchText),
      chakCode: Value(chakCode),
    );
  }

  factory Rate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rate(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<String>(json['documentId']),
      serial: serializer.fromJson<int>(json['serial']),
      pageNo: serializer.fromJson<int>(json['pageNo']),
      tehsil: serializer.fromJson<String>(json['tehsil']),
      town: serializer.fromJson<String>(json['town']),
      revenueCircle: serializer.fromJson<String>(json['revenueCircle']),
      propertyArea: serializer.fromJson<String>(json['propertyArea']),
      classification: serializer.fromJson<String>(json['classification']),
      location: serializer.fromJson<String>(json['location']),
      squareNo: serializer.fromJson<String>(json['squareNo']),
      killaNo: serializer.fromJson<String>(json['killaNo']),
      khasraNo: serializer.fromJson<String>(json['khasraNo']),
      dcRateRaw: serializer.fromJson<String>(json['dcRateRaw']),
      dcRatePkr: serializer.fromJson<int>(json['dcRatePkr']),
      unit: serializer.fromJson<String>(json['unit']),
      structureRateRaw: serializer.fromJson<String>(json['structureRateRaw']),
      structureRatePkr: serializer.fromJson<int>(json['structureRatePkr']),
      conversionTag: serializer.fromJson<int>(json['conversionTag']),
      searchText: serializer.fromJson<String>(json['searchText']),
      chakCode: serializer.fromJson<String>(json['chakCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<String>(documentId),
      'serial': serializer.toJson<int>(serial),
      'pageNo': serializer.toJson<int>(pageNo),
      'tehsil': serializer.toJson<String>(tehsil),
      'town': serializer.toJson<String>(town),
      'revenueCircle': serializer.toJson<String>(revenueCircle),
      'propertyArea': serializer.toJson<String>(propertyArea),
      'classification': serializer.toJson<String>(classification),
      'location': serializer.toJson<String>(location),
      'squareNo': serializer.toJson<String>(squareNo),
      'killaNo': serializer.toJson<String>(killaNo),
      'khasraNo': serializer.toJson<String>(khasraNo),
      'dcRateRaw': serializer.toJson<String>(dcRateRaw),
      'dcRatePkr': serializer.toJson<int>(dcRatePkr),
      'unit': serializer.toJson<String>(unit),
      'structureRateRaw': serializer.toJson<String>(structureRateRaw),
      'structureRatePkr': serializer.toJson<int>(structureRatePkr),
      'conversionTag': serializer.toJson<int>(conversionTag),
      'searchText': serializer.toJson<String>(searchText),
      'chakCode': serializer.toJson<String>(chakCode),
    };
  }

  Rate copyWith({
    int? id,
    String? documentId,
    int? serial,
    int? pageNo,
    String? tehsil,
    String? town,
    String? revenueCircle,
    String? propertyArea,
    String? classification,
    String? location,
    String? squareNo,
    String? killaNo,
    String? khasraNo,
    String? dcRateRaw,
    int? dcRatePkr,
    String? unit,
    String? structureRateRaw,
    int? structureRatePkr,
    int? conversionTag,
    String? searchText,
    String? chakCode,
  }) => Rate(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    serial: serial ?? this.serial,
    pageNo: pageNo ?? this.pageNo,
    tehsil: tehsil ?? this.tehsil,
    town: town ?? this.town,
    revenueCircle: revenueCircle ?? this.revenueCircle,
    propertyArea: propertyArea ?? this.propertyArea,
    classification: classification ?? this.classification,
    location: location ?? this.location,
    squareNo: squareNo ?? this.squareNo,
    killaNo: killaNo ?? this.killaNo,
    khasraNo: khasraNo ?? this.khasraNo,
    dcRateRaw: dcRateRaw ?? this.dcRateRaw,
    dcRatePkr: dcRatePkr ?? this.dcRatePkr,
    unit: unit ?? this.unit,
    structureRateRaw: structureRateRaw ?? this.structureRateRaw,
    structureRatePkr: structureRatePkr ?? this.structureRatePkr,
    conversionTag: conversionTag ?? this.conversionTag,
    searchText: searchText ?? this.searchText,
    chakCode: chakCode ?? this.chakCode,
  );
  Rate copyWithCompanion(RatesCompanion data) {
    return Rate(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      serial: data.serial.present ? data.serial.value : this.serial,
      pageNo: data.pageNo.present ? data.pageNo.value : this.pageNo,
      tehsil: data.tehsil.present ? data.tehsil.value : this.tehsil,
      town: data.town.present ? data.town.value : this.town,
      revenueCircle: data.revenueCircle.present
          ? data.revenueCircle.value
          : this.revenueCircle,
      propertyArea: data.propertyArea.present
          ? data.propertyArea.value
          : this.propertyArea,
      classification: data.classification.present
          ? data.classification.value
          : this.classification,
      location: data.location.present ? data.location.value : this.location,
      squareNo: data.squareNo.present ? data.squareNo.value : this.squareNo,
      killaNo: data.killaNo.present ? data.killaNo.value : this.killaNo,
      khasraNo: data.khasraNo.present ? data.khasraNo.value : this.khasraNo,
      dcRateRaw: data.dcRateRaw.present ? data.dcRateRaw.value : this.dcRateRaw,
      dcRatePkr: data.dcRatePkr.present ? data.dcRatePkr.value : this.dcRatePkr,
      unit: data.unit.present ? data.unit.value : this.unit,
      structureRateRaw: data.structureRateRaw.present
          ? data.structureRateRaw.value
          : this.structureRateRaw,
      structureRatePkr: data.structureRatePkr.present
          ? data.structureRatePkr.value
          : this.structureRatePkr,
      conversionTag: data.conversionTag.present
          ? data.conversionTag.value
          : this.conversionTag,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      chakCode: data.chakCode.present ? data.chakCode.value : this.chakCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rate(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('pageNo: $pageNo, ')
          ..write('tehsil: $tehsil, ')
          ..write('town: $town, ')
          ..write('revenueCircle: $revenueCircle, ')
          ..write('propertyArea: $propertyArea, ')
          ..write('classification: $classification, ')
          ..write('location: $location, ')
          ..write('squareNo: $squareNo, ')
          ..write('killaNo: $killaNo, ')
          ..write('khasraNo: $khasraNo, ')
          ..write('dcRateRaw: $dcRateRaw, ')
          ..write('dcRatePkr: $dcRatePkr, ')
          ..write('unit: $unit, ')
          ..write('structureRateRaw: $structureRateRaw, ')
          ..write('structureRatePkr: $structureRatePkr, ')
          ..write('conversionTag: $conversionTag, ')
          ..write('searchText: $searchText, ')
          ..write('chakCode: $chakCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    documentId,
    serial,
    pageNo,
    tehsil,
    town,
    revenueCircle,
    propertyArea,
    classification,
    location,
    squareNo,
    killaNo,
    khasraNo,
    dcRateRaw,
    dcRatePkr,
    unit,
    structureRateRaw,
    structureRatePkr,
    conversionTag,
    searchText,
    chakCode,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rate &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.serial == this.serial &&
          other.pageNo == this.pageNo &&
          other.tehsil == this.tehsil &&
          other.town == this.town &&
          other.revenueCircle == this.revenueCircle &&
          other.propertyArea == this.propertyArea &&
          other.classification == this.classification &&
          other.location == this.location &&
          other.squareNo == this.squareNo &&
          other.killaNo == this.killaNo &&
          other.khasraNo == this.khasraNo &&
          other.dcRateRaw == this.dcRateRaw &&
          other.dcRatePkr == this.dcRatePkr &&
          other.unit == this.unit &&
          other.structureRateRaw == this.structureRateRaw &&
          other.structureRatePkr == this.structureRatePkr &&
          other.conversionTag == this.conversionTag &&
          other.searchText == this.searchText &&
          other.chakCode == this.chakCode);
}

class RatesCompanion extends UpdateCompanion<Rate> {
  final Value<int> id;
  final Value<String> documentId;
  final Value<int> serial;
  final Value<int> pageNo;
  final Value<String> tehsil;
  final Value<String> town;
  final Value<String> revenueCircle;
  final Value<String> propertyArea;
  final Value<String> classification;
  final Value<String> location;
  final Value<String> squareNo;
  final Value<String> killaNo;
  final Value<String> khasraNo;
  final Value<String> dcRateRaw;
  final Value<int> dcRatePkr;
  final Value<String> unit;
  final Value<String> structureRateRaw;
  final Value<int> structureRatePkr;
  final Value<int> conversionTag;
  final Value<String> searchText;
  final Value<String> chakCode;
  const RatesCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.serial = const Value.absent(),
    this.pageNo = const Value.absent(),
    this.tehsil = const Value.absent(),
    this.town = const Value.absent(),
    this.revenueCircle = const Value.absent(),
    this.propertyArea = const Value.absent(),
    this.classification = const Value.absent(),
    this.location = const Value.absent(),
    this.squareNo = const Value.absent(),
    this.killaNo = const Value.absent(),
    this.khasraNo = const Value.absent(),
    this.dcRateRaw = const Value.absent(),
    this.dcRatePkr = const Value.absent(),
    this.unit = const Value.absent(),
    this.structureRateRaw = const Value.absent(),
    this.structureRatePkr = const Value.absent(),
    this.conversionTag = const Value.absent(),
    this.searchText = const Value.absent(),
    this.chakCode = const Value.absent(),
  });
  RatesCompanion.insert({
    this.id = const Value.absent(),
    required String documentId,
    required int serial,
    required int pageNo,
    required String tehsil,
    required String town,
    required String revenueCircle,
    required String propertyArea,
    required String classification,
    required String location,
    this.squareNo = const Value.absent(),
    this.killaNo = const Value.absent(),
    this.khasraNo = const Value.absent(),
    required String dcRateRaw,
    required int dcRatePkr,
    required String unit,
    required String structureRateRaw,
    required int structureRatePkr,
    required int conversionTag,
    required String searchText,
    this.chakCode = const Value.absent(),
  }) : documentId = Value(documentId),
       serial = Value(serial),
       pageNo = Value(pageNo),
       tehsil = Value(tehsil),
       town = Value(town),
       revenueCircle = Value(revenueCircle),
       propertyArea = Value(propertyArea),
       classification = Value(classification),
       location = Value(location),
       dcRateRaw = Value(dcRateRaw),
       dcRatePkr = Value(dcRatePkr),
       unit = Value(unit),
       structureRateRaw = Value(structureRateRaw),
       structureRatePkr = Value(structureRatePkr),
       conversionTag = Value(conversionTag),
       searchText = Value(searchText);
  static Insertable<Rate> custom({
    Expression<int>? id,
    Expression<String>? documentId,
    Expression<int>? serial,
    Expression<int>? pageNo,
    Expression<String>? tehsil,
    Expression<String>? town,
    Expression<String>? revenueCircle,
    Expression<String>? propertyArea,
    Expression<String>? classification,
    Expression<String>? location,
    Expression<String>? squareNo,
    Expression<String>? killaNo,
    Expression<String>? khasraNo,
    Expression<String>? dcRateRaw,
    Expression<int>? dcRatePkr,
    Expression<String>? unit,
    Expression<String>? structureRateRaw,
    Expression<int>? structureRatePkr,
    Expression<int>? conversionTag,
    Expression<String>? searchText,
    Expression<String>? chakCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (serial != null) 'serial': serial,
      if (pageNo != null) 'page_no': pageNo,
      if (tehsil != null) 'tehsil': tehsil,
      if (town != null) 'town': town,
      if (revenueCircle != null) 'revenue_circle': revenueCircle,
      if (propertyArea != null) 'property_area': propertyArea,
      if (classification != null) 'classification': classification,
      if (location != null) 'location': location,
      if (squareNo != null) 'square_no': squareNo,
      if (killaNo != null) 'killa_no': killaNo,
      if (khasraNo != null) 'khasra_no': khasraNo,
      if (dcRateRaw != null) 'dc_rate_raw': dcRateRaw,
      if (dcRatePkr != null) 'dc_rate_pkr': dcRatePkr,
      if (unit != null) 'unit': unit,
      if (structureRateRaw != null) 'structure_rate_raw': structureRateRaw,
      if (structureRatePkr != null) 'structure_rate_pkr': structureRatePkr,
      if (conversionTag != null) 'conversion_tag': conversionTag,
      if (searchText != null) 'search_text': searchText,
      if (chakCode != null) 'chak_code': chakCode,
    });
  }

  RatesCompanion copyWith({
    Value<int>? id,
    Value<String>? documentId,
    Value<int>? serial,
    Value<int>? pageNo,
    Value<String>? tehsil,
    Value<String>? town,
    Value<String>? revenueCircle,
    Value<String>? propertyArea,
    Value<String>? classification,
    Value<String>? location,
    Value<String>? squareNo,
    Value<String>? killaNo,
    Value<String>? khasraNo,
    Value<String>? dcRateRaw,
    Value<int>? dcRatePkr,
    Value<String>? unit,
    Value<String>? structureRateRaw,
    Value<int>? structureRatePkr,
    Value<int>? conversionTag,
    Value<String>? searchText,
    Value<String>? chakCode,
  }) {
    return RatesCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      serial: serial ?? this.serial,
      pageNo: pageNo ?? this.pageNo,
      tehsil: tehsil ?? this.tehsil,
      town: town ?? this.town,
      revenueCircle: revenueCircle ?? this.revenueCircle,
      propertyArea: propertyArea ?? this.propertyArea,
      classification: classification ?? this.classification,
      location: location ?? this.location,
      squareNo: squareNo ?? this.squareNo,
      killaNo: killaNo ?? this.killaNo,
      khasraNo: khasraNo ?? this.khasraNo,
      dcRateRaw: dcRateRaw ?? this.dcRateRaw,
      dcRatePkr: dcRatePkr ?? this.dcRatePkr,
      unit: unit ?? this.unit,
      structureRateRaw: structureRateRaw ?? this.structureRateRaw,
      structureRatePkr: structureRatePkr ?? this.structureRatePkr,
      conversionTag: conversionTag ?? this.conversionTag,
      searchText: searchText ?? this.searchText,
      chakCode: chakCode ?? this.chakCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (serial.present) {
      map['serial'] = Variable<int>(serial.value);
    }
    if (pageNo.present) {
      map['page_no'] = Variable<int>(pageNo.value);
    }
    if (tehsil.present) {
      map['tehsil'] = Variable<String>(tehsil.value);
    }
    if (town.present) {
      map['town'] = Variable<String>(town.value);
    }
    if (revenueCircle.present) {
      map['revenue_circle'] = Variable<String>(revenueCircle.value);
    }
    if (propertyArea.present) {
      map['property_area'] = Variable<String>(propertyArea.value);
    }
    if (classification.present) {
      map['classification'] = Variable<String>(classification.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (squareNo.present) {
      map['square_no'] = Variable<String>(squareNo.value);
    }
    if (killaNo.present) {
      map['killa_no'] = Variable<String>(killaNo.value);
    }
    if (khasraNo.present) {
      map['khasra_no'] = Variable<String>(khasraNo.value);
    }
    if (dcRateRaw.present) {
      map['dc_rate_raw'] = Variable<String>(dcRateRaw.value);
    }
    if (dcRatePkr.present) {
      map['dc_rate_pkr'] = Variable<int>(dcRatePkr.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (structureRateRaw.present) {
      map['structure_rate_raw'] = Variable<String>(structureRateRaw.value);
    }
    if (structureRatePkr.present) {
      map['structure_rate_pkr'] = Variable<int>(structureRatePkr.value);
    }
    if (conversionTag.present) {
      map['conversion_tag'] = Variable<int>(conversionTag.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (chakCode.present) {
      map['chak_code'] = Variable<String>(chakCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RatesCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('pageNo: $pageNo, ')
          ..write('tehsil: $tehsil, ')
          ..write('town: $town, ')
          ..write('revenueCircle: $revenueCircle, ')
          ..write('propertyArea: $propertyArea, ')
          ..write('classification: $classification, ')
          ..write('location: $location, ')
          ..write('squareNo: $squareNo, ')
          ..write('killaNo: $killaNo, ')
          ..write('khasraNo: $khasraNo, ')
          ..write('dcRateRaw: $dcRateRaw, ')
          ..write('dcRatePkr: $dcRatePkr, ')
          ..write('unit: $unit, ')
          ..write('structureRateRaw: $structureRateRaw, ')
          ..write('structureRatePkr: $structureRatePkr, ')
          ..write('conversionTag: $conversionTag, ')
          ..write('searchText: $searchText, ')
          ..write('chakCode: $chakCode')
          ..write(')'))
        .toString();
  }
}

class $FavouritesTable extends Favourites
    with TableInfo<$FavouritesTable, Favourite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavouritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<int> serial = GeneratedColumn<int>(
    'serial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtUtcMeta = const VerificationMeta(
    'savedAtUtc',
  );
  @override
  late final GeneratedColumn<String> savedAtUtc = GeneratedColumn<String>(
    'saved_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [documentId, serial, savedAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favourites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favourite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    } else if (isInserting) {
      context.missing(_serialMeta);
    }
    if (data.containsKey('saved_at_utc')) {
      context.handle(
        _savedAtUtcMeta,
        savedAtUtc.isAcceptableOrUnknown(
          data['saved_at_utc']!,
          _savedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_savedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId, serial};
  @override
  Favourite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favourite(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial'],
      )!,
      savedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_at_utc'],
      )!,
    );
  }

  @override
  $FavouritesTable createAlias(String alias) {
    return $FavouritesTable(attachedDatabase, alias);
  }
}

class Favourite extends DataClass implements Insertable<Favourite> {
  final String documentId;
  final int serial;
  final String savedAtUtc;
  const Favourite({
    required this.documentId,
    required this.serial,
    required this.savedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<String>(documentId);
    map['serial'] = Variable<int>(serial);
    map['saved_at_utc'] = Variable<String>(savedAtUtc);
    return map;
  }

  FavouritesCompanion toCompanion(bool nullToAbsent) {
    return FavouritesCompanion(
      documentId: Value(documentId),
      serial: Value(serial),
      savedAtUtc: Value(savedAtUtc),
    );
  }

  factory Favourite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favourite(
      documentId: serializer.fromJson<String>(json['documentId']),
      serial: serializer.fromJson<int>(json['serial']),
      savedAtUtc: serializer.fromJson<String>(json['savedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<String>(documentId),
      'serial': serializer.toJson<int>(serial),
      'savedAtUtc': serializer.toJson<String>(savedAtUtc),
    };
  }

  Favourite copyWith({String? documentId, int? serial, String? savedAtUtc}) =>
      Favourite(
        documentId: documentId ?? this.documentId,
        serial: serial ?? this.serial,
        savedAtUtc: savedAtUtc ?? this.savedAtUtc,
      );
  Favourite copyWithCompanion(FavouritesCompanion data) {
    return Favourite(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      serial: data.serial.present ? data.serial.value : this.serial,
      savedAtUtc: data.savedAtUtc.present
          ? data.savedAtUtc.value
          : this.savedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favourite(')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('savedAtUtc: $savedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(documentId, serial, savedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favourite &&
          other.documentId == this.documentId &&
          other.serial == this.serial &&
          other.savedAtUtc == this.savedAtUtc);
}

class FavouritesCompanion extends UpdateCompanion<Favourite> {
  final Value<String> documentId;
  final Value<int> serial;
  final Value<String> savedAtUtc;
  final Value<int> rowid;
  const FavouritesCompanion({
    this.documentId = const Value.absent(),
    this.serial = const Value.absent(),
    this.savedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavouritesCompanion.insert({
    required String documentId,
    required int serial,
    required String savedAtUtc,
    this.rowid = const Value.absent(),
  }) : documentId = Value(documentId),
       serial = Value(serial),
       savedAtUtc = Value(savedAtUtc);
  static Insertable<Favourite> custom({
    Expression<String>? documentId,
    Expression<int>? serial,
    Expression<String>? savedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (serial != null) 'serial': serial,
      if (savedAtUtc != null) 'saved_at_utc': savedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavouritesCompanion copyWith({
    Value<String>? documentId,
    Value<int>? serial,
    Value<String>? savedAtUtc,
    Value<int>? rowid,
  }) {
    return FavouritesCompanion(
      documentId: documentId ?? this.documentId,
      serial: serial ?? this.serial,
      savedAtUtc: savedAtUtc ?? this.savedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (serial.present) {
      map['serial'] = Variable<int>(serial.value);
    }
    if (savedAtUtc.present) {
      map['saved_at_utc'] = Variable<String>(savedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavouritesCompanion(')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('savedAtUtc: $savedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentsTable extends Recents with TableInfo<$RecentsTable, Recent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<int> serial = GeneratedColumn<int>(
    'serial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewedAtUtcMeta = const VerificationMeta(
    'viewedAtUtc',
  );
  @override
  late final GeneratedColumn<String> viewedAtUtc = GeneratedColumn<String>(
    'viewed_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [documentId, serial, viewedAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    } else if (isInserting) {
      context.missing(_serialMeta);
    }
    if (data.containsKey('viewed_at_utc')) {
      context.handle(
        _viewedAtUtcMeta,
        viewedAtUtc.isAcceptableOrUnknown(
          data['viewed_at_utc']!,
          _viewedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_viewedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId, serial};
  @override
  Recent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recent(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial'],
      )!,
      viewedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}viewed_at_utc'],
      )!,
    );
  }

  @override
  $RecentsTable createAlias(String alias) {
    return $RecentsTable(attachedDatabase, alias);
  }
}

class Recent extends DataClass implements Insertable<Recent> {
  final String documentId;
  final int serial;
  final String viewedAtUtc;
  const Recent({
    required this.documentId,
    required this.serial,
    required this.viewedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<String>(documentId);
    map['serial'] = Variable<int>(serial);
    map['viewed_at_utc'] = Variable<String>(viewedAtUtc);
    return map;
  }

  RecentsCompanion toCompanion(bool nullToAbsent) {
    return RecentsCompanion(
      documentId: Value(documentId),
      serial: Value(serial),
      viewedAtUtc: Value(viewedAtUtc),
    );
  }

  factory Recent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recent(
      documentId: serializer.fromJson<String>(json['documentId']),
      serial: serializer.fromJson<int>(json['serial']),
      viewedAtUtc: serializer.fromJson<String>(json['viewedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<String>(documentId),
      'serial': serializer.toJson<int>(serial),
      'viewedAtUtc': serializer.toJson<String>(viewedAtUtc),
    };
  }

  Recent copyWith({String? documentId, int? serial, String? viewedAtUtc}) =>
      Recent(
        documentId: documentId ?? this.documentId,
        serial: serial ?? this.serial,
        viewedAtUtc: viewedAtUtc ?? this.viewedAtUtc,
      );
  Recent copyWithCompanion(RecentsCompanion data) {
    return Recent(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      serial: data.serial.present ? data.serial.value : this.serial,
      viewedAtUtc: data.viewedAtUtc.present
          ? data.viewedAtUtc.value
          : this.viewedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recent(')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('viewedAtUtc: $viewedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(documentId, serial, viewedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recent &&
          other.documentId == this.documentId &&
          other.serial == this.serial &&
          other.viewedAtUtc == this.viewedAtUtc);
}

class RecentsCompanion extends UpdateCompanion<Recent> {
  final Value<String> documentId;
  final Value<int> serial;
  final Value<String> viewedAtUtc;
  final Value<int> rowid;
  const RecentsCompanion({
    this.documentId = const Value.absent(),
    this.serial = const Value.absent(),
    this.viewedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentsCompanion.insert({
    required String documentId,
    required int serial,
    required String viewedAtUtc,
    this.rowid = const Value.absent(),
  }) : documentId = Value(documentId),
       serial = Value(serial),
       viewedAtUtc = Value(viewedAtUtc);
  static Insertable<Recent> custom({
    Expression<String>? documentId,
    Expression<int>? serial,
    Expression<String>? viewedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (serial != null) 'serial': serial,
      if (viewedAtUtc != null) 'viewed_at_utc': viewedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentsCompanion copyWith({
    Value<String>? documentId,
    Value<int>? serial,
    Value<String>? viewedAtUtc,
    Value<int>? rowid,
  }) {
    return RecentsCompanion(
      documentId: documentId ?? this.documentId,
      serial: serial ?? this.serial,
      viewedAtUtc: viewedAtUtc ?? this.viewedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (serial.present) {
      map['serial'] = Variable<int>(serial.value);
    }
    if (viewedAtUtc.present) {
      map['viewed_at_utc'] = Variable<String>(viewedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentsCompanion(')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('viewedAtUtc: $viewedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, Bill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<int> serial = GeneratedColumn<int>(
    'serial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputFingerprintMeta = const VerificationMeta(
    'inputFingerprint',
  );
  @override
  late final GeneratedColumn<String> inputFingerprint = GeneratedColumn<String>(
    'input_fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotJsonMeta = const VerificationMeta(
    'snapshotJson',
  );
  @override
  late final GeneratedColumn<String> snapshotJson = GeneratedColumn<String>(
    'snapshot_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caseRefMeta = const VerificationMeta(
    'caseRef',
  );
  @override
  late final GeneratedColumn<String> caseRef = GeneratedColumn<String>(
    'case_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quantityDecimalMeta = const VerificationMeta(
    'quantityDecimal',
  );
  @override
  late final GeneratedColumn<String> quantityDecimal = GeneratedColumn<String>(
    'quantity_decimal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pctDecimalMeta = const VerificationMeta(
    'pctDecimal',
  );
  @override
  late final GeneratedColumn<String> pctDecimal = GeneratedColumn<String>(
    'pct_decimal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleRefMeta = const VerificationMeta(
    'ruleRef',
  );
  @override
  late final GeneratedColumn<String> ruleRef = GeneratedColumn<String>(
    'rule_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _landPaisaMeta = const VerificationMeta(
    'landPaisa',
  );
  @override
  late final GeneratedColumn<int> landPaisa = GeneratedColumn<int>(
    'land_paisa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feePaisaMeta = const VerificationMeta(
    'feePaisa',
  );
  @override
  late final GeneratedColumn<int> feePaisa = GeneratedColumn<int>(
    'fee_paisa',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousBillIdMeta = const VerificationMeta(
    'previousBillId',
  );
  @override
  late final GeneratedColumn<String> previousBillId = GeneratedColumn<String>(
    'previous_bill_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    serial,
    createdAtUtc,
    sessionId,
    inputFingerprint,
    snapshotJson,
    caseRef,
    quantityDecimal,
    pctDecimal,
    ruleRef,
    landPaisa,
    feePaisa,
    previousBillId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    } else if (isInserting) {
      context.missing(_serialMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('input_fingerprint')) {
      context.handle(
        _inputFingerprintMeta,
        inputFingerprint.isAcceptableOrUnknown(
          data['input_fingerprint']!,
          _inputFingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inputFingerprintMeta);
    }
    if (data.containsKey('snapshot_json')) {
      context.handle(
        _snapshotJsonMeta,
        snapshotJson.isAcceptableOrUnknown(
          data['snapshot_json']!,
          _snapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotJsonMeta);
    }
    if (data.containsKey('case_ref')) {
      context.handle(
        _caseRefMeta,
        caseRef.isAcceptableOrUnknown(data['case_ref']!, _caseRefMeta),
      );
    }
    if (data.containsKey('quantity_decimal')) {
      context.handle(
        _quantityDecimalMeta,
        quantityDecimal.isAcceptableOrUnknown(
          data['quantity_decimal']!,
          _quantityDecimalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityDecimalMeta);
    }
    if (data.containsKey('pct_decimal')) {
      context.handle(
        _pctDecimalMeta,
        pctDecimal.isAcceptableOrUnknown(data['pct_decimal']!, _pctDecimalMeta),
      );
    }
    if (data.containsKey('rule_ref')) {
      context.handle(
        _ruleRefMeta,
        ruleRef.isAcceptableOrUnknown(data['rule_ref']!, _ruleRefMeta),
      );
    }
    if (data.containsKey('land_paisa')) {
      context.handle(
        _landPaisaMeta,
        landPaisa.isAcceptableOrUnknown(data['land_paisa']!, _landPaisaMeta),
      );
    } else if (isInserting) {
      context.missing(_landPaisaMeta);
    }
    if (data.containsKey('fee_paisa')) {
      context.handle(
        _feePaisaMeta,
        feePaisa.isAcceptableOrUnknown(data['fee_paisa']!, _feePaisaMeta),
      );
    }
    if (data.containsKey('previous_bill_id')) {
      context.handle(
        _previousBillIdMeta,
        previousBillId.isAcceptableOrUnknown(
          data['previous_bill_id']!,
          _previousBillIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, inputFingerprint},
  ];
  @override
  Bill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bill(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      inputFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_fingerprint'],
      )!,
      snapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_json'],
      )!,
      caseRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_ref'],
      )!,
      quantityDecimal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_decimal'],
      )!,
      pctDecimal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pct_decimal'],
      ),
      ruleRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_ref'],
      )!,
      landPaisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}land_paisa'],
      )!,
      feePaisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_paisa'],
      ),
      previousBillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_bill_id'],
      ),
    );
  }

  @override
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }
}

class Bill extends DataClass implements Insertable<Bill> {
  final String id;
  final String documentId;
  final int serial;
  final String createdAtUtc;
  final String sessionId;
  final String inputFingerprint;
  final String snapshotJson;
  final String caseRef;
  final String quantityDecimal;
  final String? pctDecimal;
  final String ruleRef;
  final int landPaisa;
  final int? feePaisa;
  final String? previousBillId;
  const Bill({
    required this.id,
    required this.documentId,
    required this.serial,
    required this.createdAtUtc,
    required this.sessionId,
    required this.inputFingerprint,
    required this.snapshotJson,
    required this.caseRef,
    required this.quantityDecimal,
    this.pctDecimal,
    required this.ruleRef,
    required this.landPaisa,
    this.feePaisa,
    this.previousBillId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['document_id'] = Variable<String>(documentId);
    map['serial'] = Variable<int>(serial);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    map['session_id'] = Variable<String>(sessionId);
    map['input_fingerprint'] = Variable<String>(inputFingerprint);
    map['snapshot_json'] = Variable<String>(snapshotJson);
    map['case_ref'] = Variable<String>(caseRef);
    map['quantity_decimal'] = Variable<String>(quantityDecimal);
    if (!nullToAbsent || pctDecimal != null) {
      map['pct_decimal'] = Variable<String>(pctDecimal);
    }
    map['rule_ref'] = Variable<String>(ruleRef);
    map['land_paisa'] = Variable<int>(landPaisa);
    if (!nullToAbsent || feePaisa != null) {
      map['fee_paisa'] = Variable<int>(feePaisa);
    }
    if (!nullToAbsent || previousBillId != null) {
      map['previous_bill_id'] = Variable<String>(previousBillId);
    }
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      documentId: Value(documentId),
      serial: Value(serial),
      createdAtUtc: Value(createdAtUtc),
      sessionId: Value(sessionId),
      inputFingerprint: Value(inputFingerprint),
      snapshotJson: Value(snapshotJson),
      caseRef: Value(caseRef),
      quantityDecimal: Value(quantityDecimal),
      pctDecimal: pctDecimal == null && nullToAbsent
          ? const Value.absent()
          : Value(pctDecimal),
      ruleRef: Value(ruleRef),
      landPaisa: Value(landPaisa),
      feePaisa: feePaisa == null && nullToAbsent
          ? const Value.absent()
          : Value(feePaisa),
      previousBillId: previousBillId == null && nullToAbsent
          ? const Value.absent()
          : Value(previousBillId),
    );
  }

  factory Bill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bill(
      id: serializer.fromJson<String>(json['id']),
      documentId: serializer.fromJson<String>(json['documentId']),
      serial: serializer.fromJson<int>(json['serial']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      inputFingerprint: serializer.fromJson<String>(json['inputFingerprint']),
      snapshotJson: serializer.fromJson<String>(json['snapshotJson']),
      caseRef: serializer.fromJson<String>(json['caseRef']),
      quantityDecimal: serializer.fromJson<String>(json['quantityDecimal']),
      pctDecimal: serializer.fromJson<String?>(json['pctDecimal']),
      ruleRef: serializer.fromJson<String>(json['ruleRef']),
      landPaisa: serializer.fromJson<int>(json['landPaisa']),
      feePaisa: serializer.fromJson<int?>(json['feePaisa']),
      previousBillId: serializer.fromJson<String?>(json['previousBillId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'documentId': serializer.toJson<String>(documentId),
      'serial': serializer.toJson<int>(serial),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
      'sessionId': serializer.toJson<String>(sessionId),
      'inputFingerprint': serializer.toJson<String>(inputFingerprint),
      'snapshotJson': serializer.toJson<String>(snapshotJson),
      'caseRef': serializer.toJson<String>(caseRef),
      'quantityDecimal': serializer.toJson<String>(quantityDecimal),
      'pctDecimal': serializer.toJson<String?>(pctDecimal),
      'ruleRef': serializer.toJson<String>(ruleRef),
      'landPaisa': serializer.toJson<int>(landPaisa),
      'feePaisa': serializer.toJson<int?>(feePaisa),
      'previousBillId': serializer.toJson<String?>(previousBillId),
    };
  }

  Bill copyWith({
    String? id,
    String? documentId,
    int? serial,
    String? createdAtUtc,
    String? sessionId,
    String? inputFingerprint,
    String? snapshotJson,
    String? caseRef,
    String? quantityDecimal,
    Value<String?> pctDecimal = const Value.absent(),
    String? ruleRef,
    int? landPaisa,
    Value<int?> feePaisa = const Value.absent(),
    Value<String?> previousBillId = const Value.absent(),
  }) => Bill(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    serial: serial ?? this.serial,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    sessionId: sessionId ?? this.sessionId,
    inputFingerprint: inputFingerprint ?? this.inputFingerprint,
    snapshotJson: snapshotJson ?? this.snapshotJson,
    caseRef: caseRef ?? this.caseRef,
    quantityDecimal: quantityDecimal ?? this.quantityDecimal,
    pctDecimal: pctDecimal.present ? pctDecimal.value : this.pctDecimal,
    ruleRef: ruleRef ?? this.ruleRef,
    landPaisa: landPaisa ?? this.landPaisa,
    feePaisa: feePaisa.present ? feePaisa.value : this.feePaisa,
    previousBillId: previousBillId.present
        ? previousBillId.value
        : this.previousBillId,
  );
  Bill copyWithCompanion(BillsCompanion data) {
    return Bill(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      serial: data.serial.present ? data.serial.value : this.serial,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      inputFingerprint: data.inputFingerprint.present
          ? data.inputFingerprint.value
          : this.inputFingerprint,
      snapshotJson: data.snapshotJson.present
          ? data.snapshotJson.value
          : this.snapshotJson,
      caseRef: data.caseRef.present ? data.caseRef.value : this.caseRef,
      quantityDecimal: data.quantityDecimal.present
          ? data.quantityDecimal.value
          : this.quantityDecimal,
      pctDecimal: data.pctDecimal.present
          ? data.pctDecimal.value
          : this.pctDecimal,
      ruleRef: data.ruleRef.present ? data.ruleRef.value : this.ruleRef,
      landPaisa: data.landPaisa.present ? data.landPaisa.value : this.landPaisa,
      feePaisa: data.feePaisa.present ? data.feePaisa.value : this.feePaisa,
      previousBillId: data.previousBillId.present
          ? data.previousBillId.value
          : this.previousBillId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bill(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('sessionId: $sessionId, ')
          ..write('inputFingerprint: $inputFingerprint, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('caseRef: $caseRef, ')
          ..write('quantityDecimal: $quantityDecimal, ')
          ..write('pctDecimal: $pctDecimal, ')
          ..write('ruleRef: $ruleRef, ')
          ..write('landPaisa: $landPaisa, ')
          ..write('feePaisa: $feePaisa, ')
          ..write('previousBillId: $previousBillId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    serial,
    createdAtUtc,
    sessionId,
    inputFingerprint,
    snapshotJson,
    caseRef,
    quantityDecimal,
    pctDecimal,
    ruleRef,
    landPaisa,
    feePaisa,
    previousBillId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bill &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.serial == this.serial &&
          other.createdAtUtc == this.createdAtUtc &&
          other.sessionId == this.sessionId &&
          other.inputFingerprint == this.inputFingerprint &&
          other.snapshotJson == this.snapshotJson &&
          other.caseRef == this.caseRef &&
          other.quantityDecimal == this.quantityDecimal &&
          other.pctDecimal == this.pctDecimal &&
          other.ruleRef == this.ruleRef &&
          other.landPaisa == this.landPaisa &&
          other.feePaisa == this.feePaisa &&
          other.previousBillId == this.previousBillId);
}

class BillsCompanion extends UpdateCompanion<Bill> {
  final Value<String> id;
  final Value<String> documentId;
  final Value<int> serial;
  final Value<String> createdAtUtc;
  final Value<String> sessionId;
  final Value<String> inputFingerprint;
  final Value<String> snapshotJson;
  final Value<String> caseRef;
  final Value<String> quantityDecimal;
  final Value<String?> pctDecimal;
  final Value<String> ruleRef;
  final Value<int> landPaisa;
  final Value<int?> feePaisa;
  final Value<String?> previousBillId;
  final Value<int> rowid;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.serial = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.inputFingerprint = const Value.absent(),
    this.snapshotJson = const Value.absent(),
    this.caseRef = const Value.absent(),
    this.quantityDecimal = const Value.absent(),
    this.pctDecimal = const Value.absent(),
    this.ruleRef = const Value.absent(),
    this.landPaisa = const Value.absent(),
    this.feePaisa = const Value.absent(),
    this.previousBillId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillsCompanion.insert({
    required String id,
    required String documentId,
    required int serial,
    required String createdAtUtc,
    required String sessionId,
    required String inputFingerprint,
    required String snapshotJson,
    this.caseRef = const Value.absent(),
    required String quantityDecimal,
    this.pctDecimal = const Value.absent(),
    this.ruleRef = const Value.absent(),
    required int landPaisa,
    this.feePaisa = const Value.absent(),
    this.previousBillId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       documentId = Value(documentId),
       serial = Value(serial),
       createdAtUtc = Value(createdAtUtc),
       sessionId = Value(sessionId),
       inputFingerprint = Value(inputFingerprint),
       snapshotJson = Value(snapshotJson),
       quantityDecimal = Value(quantityDecimal),
       landPaisa = Value(landPaisa);
  static Insertable<Bill> custom({
    Expression<String>? id,
    Expression<String>? documentId,
    Expression<int>? serial,
    Expression<String>? createdAtUtc,
    Expression<String>? sessionId,
    Expression<String>? inputFingerprint,
    Expression<String>? snapshotJson,
    Expression<String>? caseRef,
    Expression<String>? quantityDecimal,
    Expression<String>? pctDecimal,
    Expression<String>? ruleRef,
    Expression<int>? landPaisa,
    Expression<int>? feePaisa,
    Expression<String>? previousBillId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (serial != null) 'serial': serial,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (sessionId != null) 'session_id': sessionId,
      if (inputFingerprint != null) 'input_fingerprint': inputFingerprint,
      if (snapshotJson != null) 'snapshot_json': snapshotJson,
      if (caseRef != null) 'case_ref': caseRef,
      if (quantityDecimal != null) 'quantity_decimal': quantityDecimal,
      if (pctDecimal != null) 'pct_decimal': pctDecimal,
      if (ruleRef != null) 'rule_ref': ruleRef,
      if (landPaisa != null) 'land_paisa': landPaisa,
      if (feePaisa != null) 'fee_paisa': feePaisa,
      if (previousBillId != null) 'previous_bill_id': previousBillId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillsCompanion copyWith({
    Value<String>? id,
    Value<String>? documentId,
    Value<int>? serial,
    Value<String>? createdAtUtc,
    Value<String>? sessionId,
    Value<String>? inputFingerprint,
    Value<String>? snapshotJson,
    Value<String>? caseRef,
    Value<String>? quantityDecimal,
    Value<String?>? pctDecimal,
    Value<String>? ruleRef,
    Value<int>? landPaisa,
    Value<int?>? feePaisa,
    Value<String?>? previousBillId,
    Value<int>? rowid,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      serial: serial ?? this.serial,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      sessionId: sessionId ?? this.sessionId,
      inputFingerprint: inputFingerprint ?? this.inputFingerprint,
      snapshotJson: snapshotJson ?? this.snapshotJson,
      caseRef: caseRef ?? this.caseRef,
      quantityDecimal: quantityDecimal ?? this.quantityDecimal,
      pctDecimal: pctDecimal ?? this.pctDecimal,
      ruleRef: ruleRef ?? this.ruleRef,
      landPaisa: landPaisa ?? this.landPaisa,
      feePaisa: feePaisa ?? this.feePaisa,
      previousBillId: previousBillId ?? this.previousBillId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (serial.present) {
      map['serial'] = Variable<int>(serial.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (inputFingerprint.present) {
      map['input_fingerprint'] = Variable<String>(inputFingerprint.value);
    }
    if (snapshotJson.present) {
      map['snapshot_json'] = Variable<String>(snapshotJson.value);
    }
    if (caseRef.present) {
      map['case_ref'] = Variable<String>(caseRef.value);
    }
    if (quantityDecimal.present) {
      map['quantity_decimal'] = Variable<String>(quantityDecimal.value);
    }
    if (pctDecimal.present) {
      map['pct_decimal'] = Variable<String>(pctDecimal.value);
    }
    if (ruleRef.present) {
      map['rule_ref'] = Variable<String>(ruleRef.value);
    }
    if (landPaisa.present) {
      map['land_paisa'] = Variable<int>(landPaisa.value);
    }
    if (feePaisa.present) {
      map['fee_paisa'] = Variable<int>(feePaisa.value);
    }
    if (previousBillId.present) {
      map['previous_bill_id'] = Variable<String>(previousBillId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('serial: $serial, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('sessionId: $sessionId, ')
          ..write('inputFingerprint: $inputFingerprint, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('caseRef: $caseRef, ')
          ..write('quantityDecimal: $quantityDecimal, ')
          ..write('pctDecimal: $pctDecimal, ')
          ..write('ruleRef: $ruleRef, ')
          ..write('landPaisa: $landPaisa, ')
          ..write('feePaisa: $feePaisa, ')
          ..write('previousBillId: $previousBillId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String valueJson;
  const Setting({required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), valueJson: Value(valueJson));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
    };
  }

  Setting copyWith({String? key, String? valueJson}) =>
      Setting(key: key ?? this.key, valueJson: valueJson ?? this.valueJson);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.key == this.key &&
          other.valueJson == this.valueJson);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String valueJson,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportIssuesTable extends ImportIssues
    with TableInfo<$ImportIssuesTable, ImportIssue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportIssuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageNoMeta = const VerificationMeta('pageNo');
  @override
  late final GeneratedColumn<int> pageNo = GeneratedColumn<int>(
    'page_no',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<int> serial = GeneratedColumn<int>(
    'serial',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawValueMeta = const VerificationMeta(
    'rawValue',
  );
  @override
  late final GeneratedColumn<String> rawValue = GeneratedColumn<String>(
    'raw_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolutionMeta = const VerificationMeta(
    'resolution',
  );
  @override
  late final GeneratedColumn<String> resolution = GeneratedColumn<String>(
    'resolution',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    pageNo,
    serial,
    severity,
    code,
    rawValue,
    resolution,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_issues';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportIssue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('page_no')) {
      context.handle(
        _pageNoMeta,
        pageNo.isAcceptableOrUnknown(data['page_no']!, _pageNoMeta),
      );
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('raw_value')) {
      context.handle(
        _rawValueMeta,
        rawValue.isAcceptableOrUnknown(data['raw_value']!, _rawValueMeta),
      );
    }
    if (data.containsKey('resolution')) {
      context.handle(
        _resolutionMeta,
        resolution.isAcceptableOrUnknown(data['resolution']!, _resolutionMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportIssue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportIssue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      pageNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_no'],
      ),
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial'],
      ),
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      rawValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_value'],
      ),
      resolution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $ImportIssuesTable createAlias(String alias) {
    return $ImportIssuesTable(attachedDatabase, alias);
  }
}

class ImportIssue extends DataClass implements Insertable<ImportIssue> {
  final int id;
  final String documentId;
  final int? pageNo;
  final int? serial;
  final String severity;
  final String code;
  final String? rawValue;
  final String? resolution;
  final String createdAtUtc;
  const ImportIssue({
    required this.id,
    required this.documentId,
    this.pageNo,
    this.serial,
    required this.severity,
    required this.code,
    this.rawValue,
    this.resolution,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<String>(documentId);
    if (!nullToAbsent || pageNo != null) {
      map['page_no'] = Variable<int>(pageNo);
    }
    if (!nullToAbsent || serial != null) {
      map['serial'] = Variable<int>(serial);
    }
    map['severity'] = Variable<String>(severity);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || rawValue != null) {
      map['raw_value'] = Variable<String>(rawValue);
    }
    if (!nullToAbsent || resolution != null) {
      map['resolution'] = Variable<String>(resolution);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  ImportIssuesCompanion toCompanion(bool nullToAbsent) {
    return ImportIssuesCompanion(
      id: Value(id),
      documentId: Value(documentId),
      pageNo: pageNo == null && nullToAbsent
          ? const Value.absent()
          : Value(pageNo),
      serial: serial == null && nullToAbsent
          ? const Value.absent()
          : Value(serial),
      severity: Value(severity),
      code: Value(code),
      rawValue: rawValue == null && nullToAbsent
          ? const Value.absent()
          : Value(rawValue),
      resolution: resolution == null && nullToAbsent
          ? const Value.absent()
          : Value(resolution),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory ImportIssue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportIssue(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<String>(json['documentId']),
      pageNo: serializer.fromJson<int?>(json['pageNo']),
      serial: serializer.fromJson<int?>(json['serial']),
      severity: serializer.fromJson<String>(json['severity']),
      code: serializer.fromJson<String>(json['code']),
      rawValue: serializer.fromJson<String?>(json['rawValue']),
      resolution: serializer.fromJson<String?>(json['resolution']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<String>(documentId),
      'pageNo': serializer.toJson<int?>(pageNo),
      'serial': serializer.toJson<int?>(serial),
      'severity': serializer.toJson<String>(severity),
      'code': serializer.toJson<String>(code),
      'rawValue': serializer.toJson<String?>(rawValue),
      'resolution': serializer.toJson<String?>(resolution),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  ImportIssue copyWith({
    int? id,
    String? documentId,
    Value<int?> pageNo = const Value.absent(),
    Value<int?> serial = const Value.absent(),
    String? severity,
    String? code,
    Value<String?> rawValue = const Value.absent(),
    Value<String?> resolution = const Value.absent(),
    String? createdAtUtc,
  }) => ImportIssue(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    pageNo: pageNo.present ? pageNo.value : this.pageNo,
    serial: serial.present ? serial.value : this.serial,
    severity: severity ?? this.severity,
    code: code ?? this.code,
    rawValue: rawValue.present ? rawValue.value : this.rawValue,
    resolution: resolution.present ? resolution.value : this.resolution,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  ImportIssue copyWithCompanion(ImportIssuesCompanion data) {
    return ImportIssue(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      pageNo: data.pageNo.present ? data.pageNo.value : this.pageNo,
      serial: data.serial.present ? data.serial.value : this.serial,
      severity: data.severity.present ? data.severity.value : this.severity,
      code: data.code.present ? data.code.value : this.code,
      rawValue: data.rawValue.present ? data.rawValue.value : this.rawValue,
      resolution: data.resolution.present
          ? data.resolution.value
          : this.resolution,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportIssue(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('pageNo: $pageNo, ')
          ..write('serial: $serial, ')
          ..write('severity: $severity, ')
          ..write('code: $code, ')
          ..write('rawValue: $rawValue, ')
          ..write('resolution: $resolution, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    pageNo,
    serial,
    severity,
    code,
    rawValue,
    resolution,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportIssue &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.pageNo == this.pageNo &&
          other.serial == this.serial &&
          other.severity == this.severity &&
          other.code == this.code &&
          other.rawValue == this.rawValue &&
          other.resolution == this.resolution &&
          other.createdAtUtc == this.createdAtUtc);
}

class ImportIssuesCompanion extends UpdateCompanion<ImportIssue> {
  final Value<int> id;
  final Value<String> documentId;
  final Value<int?> pageNo;
  final Value<int?> serial;
  final Value<String> severity;
  final Value<String> code;
  final Value<String?> rawValue;
  final Value<String?> resolution;
  final Value<String> createdAtUtc;
  const ImportIssuesCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.pageNo = const Value.absent(),
    this.serial = const Value.absent(),
    this.severity = const Value.absent(),
    this.code = const Value.absent(),
    this.rawValue = const Value.absent(),
    this.resolution = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
  });
  ImportIssuesCompanion.insert({
    this.id = const Value.absent(),
    required String documentId,
    this.pageNo = const Value.absent(),
    this.serial = const Value.absent(),
    required String severity,
    required String code,
    this.rawValue = const Value.absent(),
    this.resolution = const Value.absent(),
    required String createdAtUtc,
  }) : documentId = Value(documentId),
       severity = Value(severity),
       code = Value(code),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<ImportIssue> custom({
    Expression<int>? id,
    Expression<String>? documentId,
    Expression<int>? pageNo,
    Expression<int>? serial,
    Expression<String>? severity,
    Expression<String>? code,
    Expression<String>? rawValue,
    Expression<String>? resolution,
    Expression<String>? createdAtUtc,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (pageNo != null) 'page_no': pageNo,
      if (serial != null) 'serial': serial,
      if (severity != null) 'severity': severity,
      if (code != null) 'code': code,
      if (rawValue != null) 'raw_value': rawValue,
      if (resolution != null) 'resolution': resolution,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
    });
  }

  ImportIssuesCompanion copyWith({
    Value<int>? id,
    Value<String>? documentId,
    Value<int?>? pageNo,
    Value<int?>? serial,
    Value<String>? severity,
    Value<String>? code,
    Value<String?>? rawValue,
    Value<String?>? resolution,
    Value<String>? createdAtUtc,
  }) {
    return ImportIssuesCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      pageNo: pageNo ?? this.pageNo,
      serial: serial ?? this.serial,
      severity: severity ?? this.severity,
      code: code ?? this.code,
      rawValue: rawValue ?? this.rawValue,
      resolution: resolution ?? this.resolution,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (pageNo.present) {
      map['page_no'] = Variable<int>(pageNo.value);
    }
    if (serial.present) {
      map['serial'] = Variable<int>(serial.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (rawValue.present) {
      map['raw_value'] = Variable<String>(rawValue.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(resolution.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportIssuesCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('pageNo: $pageNo, ')
          ..write('serial: $serial, ')
          ..write('severity: $severity, ')
          ..write('code: $code, ')
          ..write('rawValue: $rawValue, ')
          ..write('resolution: $resolution, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GazetteDocumentsTable gazetteDocuments = $GazetteDocumentsTable(
    this,
  );
  late final $PagesTable pages = $PagesTable(this);
  late final $RatesTable rates = $RatesTable(this);
  late final $FavouritesTable favourites = $FavouritesTable(this);
  late final $RecentsTable recents = $RecentsTable(this);
  late final $BillsTable bills = $BillsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ImportIssuesTable importIssues = $ImportIssuesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    gazetteDocuments,
    pages,
    rates,
    favourites,
    recents,
    bills,
    settings,
    importIssues,
  ];
}

typedef $$GazetteDocumentsTableCreateCompanionBuilder =
    GazetteDocumentsCompanion Function({
      required String id,
      required String sha256,
      required String filename,
      required String district,
      required String tehsil,
      required String financialYear,
      Value<String?> printedDate,
      Value<String?> effectiveDate,
      required int pageCount,
      required int byteLength,
      required String state,
      required String importedAtUtc,
      Value<String?> approvedAtUtc,
      required String parserVersion,
      Value<int> rowid,
    });
typedef $$GazetteDocumentsTableUpdateCompanionBuilder =
    GazetteDocumentsCompanion Function({
      Value<String> id,
      Value<String> sha256,
      Value<String> filename,
      Value<String> district,
      Value<String> tehsil,
      Value<String> financialYear,
      Value<String?> printedDate,
      Value<String?> effectiveDate,
      Value<int> pageCount,
      Value<int> byteLength,
      Value<String> state,
      Value<String> importedAtUtc,
      Value<String?> approvedAtUtc,
      Value<String> parserVersion,
      Value<int> rowid,
    });

final class $$GazetteDocumentsTableReferences
    extends
        BaseReferences<_$AppDatabase, $GazetteDocumentsTable, GazetteDocument> {
  $$GazetteDocumentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PagesTable, List<Page>> _pagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pages,
    aliasName: 'gazette_documents__id__pages__document_id',
  );

  $$PagesTableProcessedTableManager get pagesRefs {
    final manager = $$PagesTableTableManager(
      $_db,
      $_db.pages,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RatesTable, List<Rate>> _ratesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rates,
    aliasName: 'gazette_documents__id__rates__document_id',
  );

  $$RatesTableProcessedTableManager get ratesRefs {
    final manager = $$RatesTableTableManager(
      $_db,
      $_db.rates,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ratesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GazetteDocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $GazetteDocumentsTable> {
  $$GazetteDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tehsil => $composableBuilder(
    column: $table.tehsil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get printedDate => $composableBuilder(
    column: $table.printedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importedAtUtc => $composableBuilder(
    column: $table.importedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approvedAtUtc => $composableBuilder(
    column: $table.approvedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pagesRefs(
    Expression<bool> Function($$PagesTableFilterComposer f) f,
  ) {
    final $$PagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableFilterComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ratesRefs(
    Expression<bool> Function($$RatesTableFilterComposer f) f,
  ) {
    final $$RatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rates,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RatesTableFilterComposer(
            $db: $db,
            $table: $db.rates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GazetteDocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $GazetteDocumentsTable> {
  $$GazetteDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tehsil => $composableBuilder(
    column: $table.tehsil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get printedDate => $composableBuilder(
    column: $table.printedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importedAtUtc => $composableBuilder(
    column: $table.importedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approvedAtUtc => $composableBuilder(
    column: $table.approvedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GazetteDocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GazetteDocumentsTable> {
  $$GazetteDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get filename =>
      $composableBuilder(column: $table.filename, builder: (column) => column);

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  GeneratedColumn<String> get tehsil =>
      $composableBuilder(column: $table.tehsil, builder: (column) => column);

  GeneratedColumn<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get printedDate => $composableBuilder(
    column: $table.printedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get importedAtUtc => $composableBuilder(
    column: $table.importedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get approvedAtUtc => $composableBuilder(
    column: $table.approvedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => column,
  );

  Expression<T> pagesRefs<T extends Object>(
    Expression<T> Function($$PagesTableAnnotationComposer a) f,
  ) {
    final $$PagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableAnnotationComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ratesRefs<T extends Object>(
    Expression<T> Function($$RatesTableAnnotationComposer a) f,
  ) {
    final $$RatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rates,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RatesTableAnnotationComposer(
            $db: $db,
            $table: $db.rates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GazetteDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GazetteDocumentsTable,
          GazetteDocument,
          $$GazetteDocumentsTableFilterComposer,
          $$GazetteDocumentsTableOrderingComposer,
          $$GazetteDocumentsTableAnnotationComposer,
          $$GazetteDocumentsTableCreateCompanionBuilder,
          $$GazetteDocumentsTableUpdateCompanionBuilder,
          (GazetteDocument, $$GazetteDocumentsTableReferences),
          GazetteDocument,
          PrefetchHooks Function({bool pagesRefs, bool ratesRefs})
        > {
  $$GazetteDocumentsTableTableManager(
    _$AppDatabase db,
    $GazetteDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GazetteDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GazetteDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GazetteDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> filename = const Value.absent(),
                Value<String> district = const Value.absent(),
                Value<String> tehsil = const Value.absent(),
                Value<String> financialYear = const Value.absent(),
                Value<String?> printedDate = const Value.absent(),
                Value<String?> effectiveDate = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<int> byteLength = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> importedAtUtc = const Value.absent(),
                Value<String?> approvedAtUtc = const Value.absent(),
                Value<String> parserVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GazetteDocumentsCompanion(
                id: id,
                sha256: sha256,
                filename: filename,
                district: district,
                tehsil: tehsil,
                financialYear: financialYear,
                printedDate: printedDate,
                effectiveDate: effectiveDate,
                pageCount: pageCount,
                byteLength: byteLength,
                state: state,
                importedAtUtc: importedAtUtc,
                approvedAtUtc: approvedAtUtc,
                parserVersion: parserVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sha256,
                required String filename,
                required String district,
                required String tehsil,
                required String financialYear,
                Value<String?> printedDate = const Value.absent(),
                Value<String?> effectiveDate = const Value.absent(),
                required int pageCount,
                required int byteLength,
                required String state,
                required String importedAtUtc,
                Value<String?> approvedAtUtc = const Value.absent(),
                required String parserVersion,
                Value<int> rowid = const Value.absent(),
              }) => GazetteDocumentsCompanion.insert(
                id: id,
                sha256: sha256,
                filename: filename,
                district: district,
                tehsil: tehsil,
                financialYear: financialYear,
                printedDate: printedDate,
                effectiveDate: effectiveDate,
                pageCount: pageCount,
                byteLength: byteLength,
                state: state,
                importedAtUtc: importedAtUtc,
                approvedAtUtc: approvedAtUtc,
                parserVersion: parserVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GazetteDocumentsTable, GazetteDocument>(table),
                  $$GazetteDocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pagesRefs = false, ratesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pagesRefs) db.pages,
                if (ratesRefs) db.rates,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pagesRefs)
                    await $_getPrefetchedDataByColumns<
                      GazetteDocument,
                      $GazetteDocumentsTable,
                      Page,
                      $PagesTable
                    >(
                      currentTable: table,
                      referencedTable: $$GazetteDocumentsTableReferences
                          ._pagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$GazetteDocumentsTableReferences(
                            db,
                            table,
                            p0,
                          ).pagesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'document_id',
                      typedResults: items,
                    ),
                  if (ratesRefs)
                    await $_getPrefetchedDataByColumns<
                      GazetteDocument,
                      $GazetteDocumentsTable,
                      Rate,
                      $RatesTable
                    >(
                      currentTable: table,
                      referencedTable: $$GazetteDocumentsTableReferences
                          ._ratesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$GazetteDocumentsTableReferences(
                            db,
                            table,
                            p0,
                          ).ratesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'document_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GazetteDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GazetteDocumentsTable,
      GazetteDocument,
      $$GazetteDocumentsTableFilterComposer,
      $$GazetteDocumentsTableOrderingComposer,
      $$GazetteDocumentsTableAnnotationComposer,
      $$GazetteDocumentsTableCreateCompanionBuilder,
      $$GazetteDocumentsTableUpdateCompanionBuilder,
      (GazetteDocument, $$GazetteDocumentsTableReferences),
      GazetteDocument,
      PrefetchHooks Function({bool pagesRefs, bool ratesRefs})
    >;
typedef $$PagesTableCreateCompanionBuilder =
    PagesCompanion Function({
      required String documentId,
      required int pageNo,
      required String pageText,
      Value<int> rowid,
    });
typedef $$PagesTableUpdateCompanionBuilder =
    PagesCompanion Function({
      Value<String> documentId,
      Value<int> pageNo,
      Value<String> pageText,
      Value<int> rowid,
    });

final class $$PagesTableReferences
    extends BaseReferences<_$AppDatabase, $PagesTable, Page> {
  $$PagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GazetteDocumentsTable _documentIdTable(_$AppDatabase db) => db
      .gazetteDocuments
      .createAlias('pages__document_id__gazette_documents__id');

  $$GazetteDocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<String>('document_id')!;

    final manager = $$GazetteDocumentsTableTableManager(
      $_db,
      $_db.gazetteDocuments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PagesTableFilterComposer extends Composer<_$AppDatabase, $PagesTable> {
  $$PagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pageText => $composableBuilder(
    column: $table.pageText,
    builder: (column) => ColumnFilters(column),
  );

  $$GazetteDocumentsTableFilterComposer get documentId {
    final $$GazetteDocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.gazetteDocuments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GazetteDocumentsTableFilterComposer(
            $db: $db,
            $table: $db.gazetteDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagesTableOrderingComposer
    extends Composer<_$AppDatabase, $PagesTable> {
  $$PagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageText => $composableBuilder(
    column: $table.pageText,
    builder: (column) => ColumnOrderings(column),
  );

  $$GazetteDocumentsTableOrderingComposer get documentId {
    final $$GazetteDocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.gazetteDocuments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GazetteDocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.gazetteDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PagesTable> {
  $$PagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pageNo =>
      $composableBuilder(column: $table.pageNo, builder: (column) => column);

  GeneratedColumn<String> get pageText =>
      $composableBuilder(column: $table.pageText, builder: (column) => column);

  $$GazetteDocumentsTableAnnotationComposer get documentId {
    final $$GazetteDocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.gazetteDocuments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GazetteDocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.gazetteDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PagesTable,
          Page,
          $$PagesTableFilterComposer,
          $$PagesTableOrderingComposer,
          $$PagesTableAnnotationComposer,
          $$PagesTableCreateCompanionBuilder,
          $$PagesTableUpdateCompanionBuilder,
          (Page, $$PagesTableReferences),
          Page,
          PrefetchHooks Function({bool documentId})
        > {
  $$PagesTableTableManager(_$AppDatabase db, $PagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> documentId = const Value.absent(),
                Value<int> pageNo = const Value.absent(),
                Value<String> pageText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagesCompanion(
                documentId: documentId,
                pageNo: pageNo,
                pageText: pageText,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentId,
                required int pageNo,
                required String pageText,
                Value<int> rowid = const Value.absent(),
              }) => PagesCompanion.insert(
                documentId: documentId,
                pageNo: pageNo,
                pageText: pageText,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagesTable, Page>(table),
                  $$PagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (documentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.documentId,
                                referencedTable: $$PagesTableReferences
                                    ._documentIdTable(db),
                                referencedColumn: $$PagesTableReferences
                                    ._documentIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PagesTable,
      Page,
      $$PagesTableFilterComposer,
      $$PagesTableOrderingComposer,
      $$PagesTableAnnotationComposer,
      $$PagesTableCreateCompanionBuilder,
      $$PagesTableUpdateCompanionBuilder,
      (Page, $$PagesTableReferences),
      Page,
      PrefetchHooks Function({bool documentId})
    >;
typedef $$RatesTableCreateCompanionBuilder =
    RatesCompanion Function({
      Value<int> id,
      required String documentId,
      required int serial,
      required int pageNo,
      required String tehsil,
      required String town,
      required String revenueCircle,
      required String propertyArea,
      required String classification,
      required String location,
      Value<String> squareNo,
      Value<String> killaNo,
      Value<String> khasraNo,
      required String dcRateRaw,
      required int dcRatePkr,
      required String unit,
      required String structureRateRaw,
      required int structureRatePkr,
      required int conversionTag,
      required String searchText,
      Value<String> chakCode,
    });
typedef $$RatesTableUpdateCompanionBuilder =
    RatesCompanion Function({
      Value<int> id,
      Value<String> documentId,
      Value<int> serial,
      Value<int> pageNo,
      Value<String> tehsil,
      Value<String> town,
      Value<String> revenueCircle,
      Value<String> propertyArea,
      Value<String> classification,
      Value<String> location,
      Value<String> squareNo,
      Value<String> killaNo,
      Value<String> khasraNo,
      Value<String> dcRateRaw,
      Value<int> dcRatePkr,
      Value<String> unit,
      Value<String> structureRateRaw,
      Value<int> structureRatePkr,
      Value<int> conversionTag,
      Value<String> searchText,
      Value<String> chakCode,
    });

final class $$RatesTableReferences
    extends BaseReferences<_$AppDatabase, $RatesTable, Rate> {
  $$RatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GazetteDocumentsTable _documentIdTable(_$AppDatabase db) => db
      .gazetteDocuments
      .createAlias('rates__document_id__gazette_documents__id');

  $$GazetteDocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<String>('document_id')!;

    final manager = $$GazetteDocumentsTableTableManager(
      $_db,
      $_db.gazetteDocuments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RatesTableFilterComposer extends Composer<_$AppDatabase, $RatesTable> {
  $$RatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tehsil => $composableBuilder(
    column: $table.tehsil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get town => $composableBuilder(
    column: $table.town,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revenueCircle => $composableBuilder(
    column: $table.revenueCircle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get propertyArea => $composableBuilder(
    column: $table.propertyArea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classification => $composableBuilder(
    column: $table.classification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get squareNo => $composableBuilder(
    column: $table.squareNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get killaNo => $composableBuilder(
    column: $table.killaNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get khasraNo => $composableBuilder(
    column: $table.khasraNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dcRateRaw => $composableBuilder(
    column: $table.dcRateRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dcRatePkr => $composableBuilder(
    column: $table.dcRatePkr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get structureRateRaw => $composableBuilder(
    column: $table.structureRateRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get structureRatePkr => $composableBuilder(
    column: $table.structureRatePkr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get conversionTag => $composableBuilder(
    column: $table.conversionTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chakCode => $composableBuilder(
    column: $table.chakCode,
    builder: (column) => ColumnFilters(column),
  );

  $$GazetteDocumentsTableFilterComposer get documentId {
    final $$GazetteDocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.gazetteDocuments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GazetteDocumentsTableFilterComposer(
            $db: $db,
            $table: $db.gazetteDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RatesTableOrderingComposer
    extends Composer<_$AppDatabase, $RatesTable> {
  $$RatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tehsil => $composableBuilder(
    column: $table.tehsil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get town => $composableBuilder(
    column: $table.town,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revenueCircle => $composableBuilder(
    column: $table.revenueCircle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get propertyArea => $composableBuilder(
    column: $table.propertyArea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classification => $composableBuilder(
    column: $table.classification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get squareNo => $composableBuilder(
    column: $table.squareNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get killaNo => $composableBuilder(
    column: $table.killaNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get khasraNo => $composableBuilder(
    column: $table.khasraNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dcRateRaw => $composableBuilder(
    column: $table.dcRateRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dcRatePkr => $composableBuilder(
    column: $table.dcRatePkr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get structureRateRaw => $composableBuilder(
    column: $table.structureRateRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get structureRatePkr => $composableBuilder(
    column: $table.structureRatePkr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get conversionTag => $composableBuilder(
    column: $table.conversionTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chakCode => $composableBuilder(
    column: $table.chakCode,
    builder: (column) => ColumnOrderings(column),
  );

  $$GazetteDocumentsTableOrderingComposer get documentId {
    final $$GazetteDocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.gazetteDocuments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GazetteDocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.gazetteDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RatesTable> {
  $$RatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<int> get pageNo =>
      $composableBuilder(column: $table.pageNo, builder: (column) => column);

  GeneratedColumn<String> get tehsil =>
      $composableBuilder(column: $table.tehsil, builder: (column) => column);

  GeneratedColumn<String> get town =>
      $composableBuilder(column: $table.town, builder: (column) => column);

  GeneratedColumn<String> get revenueCircle => $composableBuilder(
    column: $table.revenueCircle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get propertyArea => $composableBuilder(
    column: $table.propertyArea,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classification => $composableBuilder(
    column: $table.classification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get squareNo =>
      $composableBuilder(column: $table.squareNo, builder: (column) => column);

  GeneratedColumn<String> get killaNo =>
      $composableBuilder(column: $table.killaNo, builder: (column) => column);

  GeneratedColumn<String> get khasraNo =>
      $composableBuilder(column: $table.khasraNo, builder: (column) => column);

  GeneratedColumn<String> get dcRateRaw =>
      $composableBuilder(column: $table.dcRateRaw, builder: (column) => column);

  GeneratedColumn<int> get dcRatePkr =>
      $composableBuilder(column: $table.dcRatePkr, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get structureRateRaw => $composableBuilder(
    column: $table.structureRateRaw,
    builder: (column) => column,
  );

  GeneratedColumn<int> get structureRatePkr => $composableBuilder(
    column: $table.structureRatePkr,
    builder: (column) => column,
  );

  GeneratedColumn<int> get conversionTag => $composableBuilder(
    column: $table.conversionTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chakCode =>
      $composableBuilder(column: $table.chakCode, builder: (column) => column);

  $$GazetteDocumentsTableAnnotationComposer get documentId {
    final $$GazetteDocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.gazetteDocuments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GazetteDocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.gazetteDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RatesTable,
          Rate,
          $$RatesTableFilterComposer,
          $$RatesTableOrderingComposer,
          $$RatesTableAnnotationComposer,
          $$RatesTableCreateCompanionBuilder,
          $$RatesTableUpdateCompanionBuilder,
          (Rate, $$RatesTableReferences),
          Rate,
          PrefetchHooks Function({bool documentId})
        > {
  $$RatesTableTableManager(_$AppDatabase db, $RatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<int> serial = const Value.absent(),
                Value<int> pageNo = const Value.absent(),
                Value<String> tehsil = const Value.absent(),
                Value<String> town = const Value.absent(),
                Value<String> revenueCircle = const Value.absent(),
                Value<String> propertyArea = const Value.absent(),
                Value<String> classification = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> squareNo = const Value.absent(),
                Value<String> killaNo = const Value.absent(),
                Value<String> khasraNo = const Value.absent(),
                Value<String> dcRateRaw = const Value.absent(),
                Value<int> dcRatePkr = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> structureRateRaw = const Value.absent(),
                Value<int> structureRatePkr = const Value.absent(),
                Value<int> conversionTag = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<String> chakCode = const Value.absent(),
              }) => RatesCompanion(
                id: id,
                documentId: documentId,
                serial: serial,
                pageNo: pageNo,
                tehsil: tehsil,
                town: town,
                revenueCircle: revenueCircle,
                propertyArea: propertyArea,
                classification: classification,
                location: location,
                squareNo: squareNo,
                killaNo: killaNo,
                khasraNo: khasraNo,
                dcRateRaw: dcRateRaw,
                dcRatePkr: dcRatePkr,
                unit: unit,
                structureRateRaw: structureRateRaw,
                structureRatePkr: structureRatePkr,
                conversionTag: conversionTag,
                searchText: searchText,
                chakCode: chakCode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String documentId,
                required int serial,
                required int pageNo,
                required String tehsil,
                required String town,
                required String revenueCircle,
                required String propertyArea,
                required String classification,
                required String location,
                Value<String> squareNo = const Value.absent(),
                Value<String> killaNo = const Value.absent(),
                Value<String> khasraNo = const Value.absent(),
                required String dcRateRaw,
                required int dcRatePkr,
                required String unit,
                required String structureRateRaw,
                required int structureRatePkr,
                required int conversionTag,
                required String searchText,
                Value<String> chakCode = const Value.absent(),
              }) => RatesCompanion.insert(
                id: id,
                documentId: documentId,
                serial: serial,
                pageNo: pageNo,
                tehsil: tehsil,
                town: town,
                revenueCircle: revenueCircle,
                propertyArea: propertyArea,
                classification: classification,
                location: location,
                squareNo: squareNo,
                killaNo: killaNo,
                khasraNo: khasraNo,
                dcRateRaw: dcRateRaw,
                dcRatePkr: dcRatePkr,
                unit: unit,
                structureRateRaw: structureRateRaw,
                structureRatePkr: structureRatePkr,
                conversionTag: conversionTag,
                searchText: searchText,
                chakCode: chakCode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RatesTable, Rate>(table),
                  $$RatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (documentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.documentId,
                                referencedTable: $$RatesTableReferences
                                    ._documentIdTable(db),
                                referencedColumn: $$RatesTableReferences
                                    ._documentIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RatesTable,
      Rate,
      $$RatesTableFilterComposer,
      $$RatesTableOrderingComposer,
      $$RatesTableAnnotationComposer,
      $$RatesTableCreateCompanionBuilder,
      $$RatesTableUpdateCompanionBuilder,
      (Rate, $$RatesTableReferences),
      Rate,
      PrefetchHooks Function({bool documentId})
    >;
typedef $$FavouritesTableCreateCompanionBuilder =
    FavouritesCompanion Function({
      required String documentId,
      required int serial,
      required String savedAtUtc,
      Value<int> rowid,
    });
typedef $$FavouritesTableUpdateCompanionBuilder =
    FavouritesCompanion Function({
      Value<String> documentId,
      Value<int> serial,
      Value<String> savedAtUtc,
      Value<int> rowid,
    });

class $$FavouritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavouritesTable> {
  $$FavouritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedAtUtc => $composableBuilder(
    column: $table.savedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavouritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavouritesTable> {
  $$FavouritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedAtUtc => $composableBuilder(
    column: $table.savedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavouritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavouritesTable> {
  $$FavouritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<String> get savedAtUtc => $composableBuilder(
    column: $table.savedAtUtc,
    builder: (column) => column,
  );
}

class $$FavouritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavouritesTable,
          Favourite,
          $$FavouritesTableFilterComposer,
          $$FavouritesTableOrderingComposer,
          $$FavouritesTableAnnotationComposer,
          $$FavouritesTableCreateCompanionBuilder,
          $$FavouritesTableUpdateCompanionBuilder,
          (
            Favourite,
            BaseReferences<_$AppDatabase, $FavouritesTable, Favourite>,
          ),
          Favourite,
          PrefetchHooks Function()
        > {
  $$FavouritesTableTableManager(_$AppDatabase db, $FavouritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavouritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavouritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavouritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> documentId = const Value.absent(),
                Value<int> serial = const Value.absent(),
                Value<String> savedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavouritesCompanion(
                documentId: documentId,
                serial: serial,
                savedAtUtc: savedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentId,
                required int serial,
                required String savedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => FavouritesCompanion.insert(
                documentId: documentId,
                serial: serial,
                savedAtUtc: savedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavouritesTable, Favourite>(table),
                  BaseReferences<_$AppDatabase, $FavouritesTable, Favourite>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavouritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavouritesTable,
      Favourite,
      $$FavouritesTableFilterComposer,
      $$FavouritesTableOrderingComposer,
      $$FavouritesTableAnnotationComposer,
      $$FavouritesTableCreateCompanionBuilder,
      $$FavouritesTableUpdateCompanionBuilder,
      (Favourite, BaseReferences<_$AppDatabase, $FavouritesTable, Favourite>),
      Favourite,
      PrefetchHooks Function()
    >;
typedef $$RecentsTableCreateCompanionBuilder =
    RecentsCompanion Function({
      required String documentId,
      required int serial,
      required String viewedAtUtc,
      Value<int> rowid,
    });
typedef $$RecentsTableUpdateCompanionBuilder =
    RecentsCompanion Function({
      Value<String> documentId,
      Value<int> serial,
      Value<String> viewedAtUtc,
      Value<int> rowid,
    });

class $$RecentsTableFilterComposer
    extends Composer<_$AppDatabase, $RecentsTable> {
  $$RecentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get viewedAtUtc => $composableBuilder(
    column: $table.viewedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentsTable> {
  $$RecentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get viewedAtUtc => $composableBuilder(
    column: $table.viewedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentsTable> {
  $$RecentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<String> get viewedAtUtc => $composableBuilder(
    column: $table.viewedAtUtc,
    builder: (column) => column,
  );
}

class $$RecentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentsTable,
          Recent,
          $$RecentsTableFilterComposer,
          $$RecentsTableOrderingComposer,
          $$RecentsTableAnnotationComposer,
          $$RecentsTableCreateCompanionBuilder,
          $$RecentsTableUpdateCompanionBuilder,
          (Recent, BaseReferences<_$AppDatabase, $RecentsTable, Recent>),
          Recent,
          PrefetchHooks Function()
        > {
  $$RecentsTableTableManager(_$AppDatabase db, $RecentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> documentId = const Value.absent(),
                Value<int> serial = const Value.absent(),
                Value<String> viewedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentsCompanion(
                documentId: documentId,
                serial: serial,
                viewedAtUtc: viewedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentId,
                required int serial,
                required String viewedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => RecentsCompanion.insert(
                documentId: documentId,
                serial: serial,
                viewedAtUtc: viewedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentsTable, Recent>(table),
                  BaseReferences<_$AppDatabase, $RecentsTable, Recent>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentsTable,
      Recent,
      $$RecentsTableFilterComposer,
      $$RecentsTableOrderingComposer,
      $$RecentsTableAnnotationComposer,
      $$RecentsTableCreateCompanionBuilder,
      $$RecentsTableUpdateCompanionBuilder,
      (Recent, BaseReferences<_$AppDatabase, $RecentsTable, Recent>),
      Recent,
      PrefetchHooks Function()
    >;
typedef $$BillsTableCreateCompanionBuilder =
    BillsCompanion Function({
      required String id,
      required String documentId,
      required int serial,
      required String createdAtUtc,
      required String sessionId,
      required String inputFingerprint,
      required String snapshotJson,
      Value<String> caseRef,
      required String quantityDecimal,
      Value<String?> pctDecimal,
      Value<String> ruleRef,
      required int landPaisa,
      Value<int?> feePaisa,
      Value<String?> previousBillId,
      Value<int> rowid,
    });
typedef $$BillsTableUpdateCompanionBuilder =
    BillsCompanion Function({
      Value<String> id,
      Value<String> documentId,
      Value<int> serial,
      Value<String> createdAtUtc,
      Value<String> sessionId,
      Value<String> inputFingerprint,
      Value<String> snapshotJson,
      Value<String> caseRef,
      Value<String> quantityDecimal,
      Value<String?> pctDecimal,
      Value<String> ruleRef,
      Value<int> landPaisa,
      Value<int?> feePaisa,
      Value<String?> previousBillId,
      Value<int> rowid,
    });

class $$BillsTableFilterComposer extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputFingerprint => $composableBuilder(
    column: $table.inputFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caseRef => $composableBuilder(
    column: $table.caseRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityDecimal => $composableBuilder(
    column: $table.quantityDecimal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pctDecimal => $composableBuilder(
    column: $table.pctDecimal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleRef => $composableBuilder(
    column: $table.ruleRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get landPaisa => $composableBuilder(
    column: $table.landPaisa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feePaisa => $composableBuilder(
    column: $table.feePaisa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousBillId => $composableBuilder(
    column: $table.previousBillId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputFingerprint => $composableBuilder(
    column: $table.inputFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caseRef => $composableBuilder(
    column: $table.caseRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityDecimal => $composableBuilder(
    column: $table.quantityDecimal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pctDecimal => $composableBuilder(
    column: $table.pctDecimal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleRef => $composableBuilder(
    column: $table.ruleRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get landPaisa => $composableBuilder(
    column: $table.landPaisa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feePaisa => $composableBuilder(
    column: $table.feePaisa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousBillId => $composableBuilder(
    column: $table.previousBillId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get inputFingerprint => $composableBuilder(
    column: $table.inputFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get caseRef =>
      $composableBuilder(column: $table.caseRef, builder: (column) => column);

  GeneratedColumn<String> get quantityDecimal => $composableBuilder(
    column: $table.quantityDecimal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pctDecimal => $composableBuilder(
    column: $table.pctDecimal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleRef =>
      $composableBuilder(column: $table.ruleRef, builder: (column) => column);

  GeneratedColumn<int> get landPaisa =>
      $composableBuilder(column: $table.landPaisa, builder: (column) => column);

  GeneratedColumn<int> get feePaisa =>
      $composableBuilder(column: $table.feePaisa, builder: (column) => column);

  GeneratedColumn<String> get previousBillId => $composableBuilder(
    column: $table.previousBillId,
    builder: (column) => column,
  );
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillsTable,
          Bill,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (Bill, BaseReferences<_$AppDatabase, $BillsTable, Bill>),
          Bill,
          PrefetchHooks Function()
        > {
  $$BillsTableTableManager(_$AppDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<int> serial = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> inputFingerprint = const Value.absent(),
                Value<String> snapshotJson = const Value.absent(),
                Value<String> caseRef = const Value.absent(),
                Value<String> quantityDecimal = const Value.absent(),
                Value<String?> pctDecimal = const Value.absent(),
                Value<String> ruleRef = const Value.absent(),
                Value<int> landPaisa = const Value.absent(),
                Value<int?> feePaisa = const Value.absent(),
                Value<String?> previousBillId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                documentId: documentId,
                serial: serial,
                createdAtUtc: createdAtUtc,
                sessionId: sessionId,
                inputFingerprint: inputFingerprint,
                snapshotJson: snapshotJson,
                caseRef: caseRef,
                quantityDecimal: quantityDecimal,
                pctDecimal: pctDecimal,
                ruleRef: ruleRef,
                landPaisa: landPaisa,
                feePaisa: feePaisa,
                previousBillId: previousBillId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String documentId,
                required int serial,
                required String createdAtUtc,
                required String sessionId,
                required String inputFingerprint,
                required String snapshotJson,
                Value<String> caseRef = const Value.absent(),
                required String quantityDecimal,
                Value<String?> pctDecimal = const Value.absent(),
                Value<String> ruleRef = const Value.absent(),
                required int landPaisa,
                Value<int?> feePaisa = const Value.absent(),
                Value<String?> previousBillId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillsCompanion.insert(
                id: id,
                documentId: documentId,
                serial: serial,
                createdAtUtc: createdAtUtc,
                sessionId: sessionId,
                inputFingerprint: inputFingerprint,
                snapshotJson: snapshotJson,
                caseRef: caseRef,
                quantityDecimal: quantityDecimal,
                pctDecimal: pctDecimal,
                ruleRef: ruleRef,
                landPaisa: landPaisa,
                feePaisa: feePaisa,
                previousBillId: previousBillId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTable, Bill>(table),
                  BaseReferences<_$AppDatabase, $BillsTable, Bill>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillsTable,
      Bill,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (Bill, BaseReferences<_$AppDatabase, $BillsTable, Bill>),
      Bill,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String valueJson,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$ImportIssuesTableCreateCompanionBuilder =
    ImportIssuesCompanion Function({
      Value<int> id,
      required String documentId,
      Value<int?> pageNo,
      Value<int?> serial,
      required String severity,
      required String code,
      Value<String?> rawValue,
      Value<String?> resolution,
      required String createdAtUtc,
    });
typedef $$ImportIssuesTableUpdateCompanionBuilder =
    ImportIssuesCompanion Function({
      Value<int> id,
      Value<String> documentId,
      Value<int?> pageNo,
      Value<int?> serial,
      Value<String> severity,
      Value<String> code,
      Value<String?> rawValue,
      Value<String?> resolution,
      Value<String> createdAtUtc,
    });

class $$ImportIssuesTableFilterComposer
    extends Composer<_$AppDatabase, $ImportIssuesTable> {
  $$ImportIssuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawValue => $composableBuilder(
    column: $table.rawValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportIssuesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportIssuesTable> {
  $$ImportIssuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawValue => $composableBuilder(
    column: $table.rawValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportIssuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportIssuesTable> {
  $$ImportIssuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageNo =>
      $composableBuilder(column: $table.pageNo, builder: (column) => column);

  GeneratedColumn<int> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get rawValue =>
      $composableBuilder(column: $table.rawValue, builder: (column) => column);

  GeneratedColumn<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $$ImportIssuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportIssuesTable,
          ImportIssue,
          $$ImportIssuesTableFilterComposer,
          $$ImportIssuesTableOrderingComposer,
          $$ImportIssuesTableAnnotationComposer,
          $$ImportIssuesTableCreateCompanionBuilder,
          $$ImportIssuesTableUpdateCompanionBuilder,
          (
            ImportIssue,
            BaseReferences<_$AppDatabase, $ImportIssuesTable, ImportIssue>,
          ),
          ImportIssue,
          PrefetchHooks Function()
        > {
  $$ImportIssuesTableTableManager(_$AppDatabase db, $ImportIssuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportIssuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportIssuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportIssuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<int?> pageNo = const Value.absent(),
                Value<int?> serial = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String?> rawValue = const Value.absent(),
                Value<String?> resolution = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
              }) => ImportIssuesCompanion(
                id: id,
                documentId: documentId,
                pageNo: pageNo,
                serial: serial,
                severity: severity,
                code: code,
                rawValue: rawValue,
                resolution: resolution,
                createdAtUtc: createdAtUtc,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String documentId,
                Value<int?> pageNo = const Value.absent(),
                Value<int?> serial = const Value.absent(),
                required String severity,
                required String code,
                Value<String?> rawValue = const Value.absent(),
                Value<String?> resolution = const Value.absent(),
                required String createdAtUtc,
              }) => ImportIssuesCompanion.insert(
                id: id,
                documentId: documentId,
                pageNo: pageNo,
                serial: serial,
                severity: severity,
                code: code,
                rawValue: rawValue,
                resolution: resolution,
                createdAtUtc: createdAtUtc,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportIssuesTable, ImportIssue>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportIssuesTable,
                    ImportIssue
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportIssuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportIssuesTable,
      ImportIssue,
      $$ImportIssuesTableFilterComposer,
      $$ImportIssuesTableOrderingComposer,
      $$ImportIssuesTableAnnotationComposer,
      $$ImportIssuesTableCreateCompanionBuilder,
      $$ImportIssuesTableUpdateCompanionBuilder,
      (
        ImportIssue,
        BaseReferences<_$AppDatabase, $ImportIssuesTable, ImportIssue>,
      ),
      ImportIssue,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GazetteDocumentsTableTableManager get gazetteDocuments =>
      $$GazetteDocumentsTableTableManager(_db, _db.gazetteDocuments);
  $$PagesTableTableManager get pages =>
      $$PagesTableTableManager(_db, _db.pages);
  $$RatesTableTableManager get rates =>
      $$RatesTableTableManager(_db, _db.rates);
  $$FavouritesTableTableManager get favourites =>
      $$FavouritesTableTableManager(_db, _db.favourites);
  $$RecentsTableTableManager get recents =>
      $$RecentsTableTableManager(_db, _db.recents);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ImportIssuesTableTableManager get importIssues =>
      $$ImportIssuesTableTableManager(_db, _db.importIssues);
}
