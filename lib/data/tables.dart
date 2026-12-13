import 'package:drift/drift.dart';

class GazetteDocuments extends Table {
  TextColumn get id => text()();
  TextColumn get sha256 => text().withLength(min: 64, max: 64)();
  TextColumn get filename => text()();
  TextColumn get district => text()();
  TextColumn get tehsil => text()();
  TextColumn get financialYear => text()();
  TextColumn get printedDate => text().nullable()();
  TextColumn get effectiveDate => text().nullable()();
  IntColumn get pageCount => integer()();
  IntColumn get byteLength => integer()();
  TextColumn get state => text()();
  TextColumn get importedAtUtc => text()();
  TextColumn get approvedAtUtc => text().nullable()();
  TextColumn get parserVersion => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class Pages extends Table {
  TextColumn get documentId =>
      text().references(GazetteDocuments, #id, onDelete: KeyAction.restrict)();
  IntColumn get pageNo => integer()();
  TextColumn get pageText => text()();

  @override
  Set<Column> get primaryKey => {documentId, pageNo};
}

class Rates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get documentId =>
      text().references(GazetteDocuments, #id, onDelete: KeyAction.restrict)();
  IntColumn get serial => integer()();
  IntColumn get pageNo => integer()();
  TextColumn get tehsil => text()();
  TextColumn get town => text()();
  TextColumn get revenueCircle => text()();
  TextColumn get propertyArea => text()();
  TextColumn get classification => text()();
  TextColumn get location => text()();
  TextColumn get squareNo => text().withDefault(const Constant(''))();
  TextColumn get killaNo => text().withDefault(const Constant(''))();
  TextColumn get khasraNo => text().withDefault(const Constant(''))();
  TextColumn get dcRateRaw => text()();
  IntColumn get dcRatePkr => integer()();
  TextColumn get unit => text()();
  TextColumn get structureRateRaw => text()();
  IntColumn get structureRatePkr => integer()();
  IntColumn get conversionTag => integer()();
  TextColumn get searchText => text()();
  TextColumn get chakCode => text().withDefault(const Constant(''))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {documentId, serial},
  ];
}

class Favourites extends Table {
  TextColumn get documentId => text()();
  IntColumn get serial => integer()();
  TextColumn get savedAtUtc => text()();

  @override
  Set<Column> get primaryKey => {documentId, serial};
}

class Recents extends Table {
  TextColumn get documentId => text()();
  IntColumn get serial => integer()();
  TextColumn get viewedAtUtc => text()();

  @override
  Set<Column> get primaryKey => {documentId, serial};
}

class Bills extends Table {
  TextColumn get id => text()();
  TextColumn get documentId => text()();
  IntColumn get serial => integer()();
  TextColumn get createdAtUtc => text()();
  TextColumn get sessionId => text()();
  TextColumn get inputFingerprint => text()();
  TextColumn get snapshotJson => text()();
  TextColumn get caseRef => text().withDefault(const Constant(''))();
  TextColumn get quantityDecimal => text()();
  TextColumn get pctDecimal => text().nullable()();
  TextColumn get ruleRef => text().withDefault(const Constant(''))();
  IntColumn get landPaisa => integer()();
  IntColumn get feePaisa => integer().nullable()();
  TextColumn get previousBillId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {sessionId, inputFingerprint},
  ];
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class ImportIssues extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get documentId => text()();
  IntColumn get pageNo => integer().nullable()();
  IntColumn get serial => integer().nullable()();
  TextColumn get severity => text()();
  TextColumn get code => text()();
  TextColumn get rawValue => text().nullable()();
  TextColumn get resolution => text().nullable()();
  TextColumn get createdAtUtc => text()();
}
