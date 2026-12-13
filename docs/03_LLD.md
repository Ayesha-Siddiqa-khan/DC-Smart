# Low-Level Design (LLD)
DC Smart | v1.0 | 13 12 2026

## 1. Repository structure
```text
lib/
  main.dart
  app/{app.dart,router.dart,theme.dart,bootstrap.dart}
  core/{money.dart,formatters.dart,errors.dart,platform_capabilities.dart}
  data/{database.dart,tables.dart,migrations.dart,daos/,pdf_vault/}
  features/
    gazette/{domain/,data/,application/,presentation/}
    search/{domain/,data/,application/,presentation/}
    detail/{application/,presentation/}
    billing/{domain/,data/,application/,presentation/}
    reports/{domain/,application/,adapters/,presentation/}
    saved/{data/,presentation/}
    recent/{data/,presentation/}
    pdf_search/{application/,presentation/}
    import/{domain/,application/,adapters/,presentation/}
    settings/{application/,presentation/}
    backup/{application/,adapters/,presentation/}
    help/presentation/
assets/{gazette/,fonts/}
test/{unit/,repository/,widget/,fixtures/}
integration_test/{android_windows/,platform_parity/}
```
Pin actual Flutter SDK, CI toolchains and package versions after spike. Use Dart null safety, linting, dependency injection through Riverpod; no business logic in widgets. Routes `/search`, `/conversion`, `/saved`, `/billing`, `/recent`, `/pdf-search`, `/help`, `/settings`, `/backup`, `/import`, `/rate/:documentId/:serial`, `/bill/:id`, `/pdf/:documentId/:page`. Deep links validate identifiers, navigate to error for missing source.

## 2. Domain and contracts
Use immutable value objects: `GazetteId`, `RateKey(documentId, serial)`, `GazetteDocument`, `RateRecord` (all raw fields + numeric PKR, conversion flag), `SearchSpec`, `FacetOptions`, `SearchResult`, `BillDraft`, `BillSnapshot`, `ReportArtifact`, `ImportReview`, `BackupManifest`. JSON serialization versioned; never use serial alone across Gazettes. `RateRecord` raw strings preserved, numeric parser removes commas only after validating format; integer PKR nonnegative. Blank identifier displayed as Not listed (not zero). Dates internal UTC ISO 8601, source effective/printed dates ISO date-only; use Asia/Karachi timezone and `DateFormat('dd MM yyyy')`, `DateFormat('hh:mm a')` for UI/report. Store timestamp UTC, do not round-trip through display string. Use English locale for formatting. `DateFormat('DD MM YYYY')` is NOT the Dart date pattern.

```dart
abstract interface class RateRepository {
  Future<SearchResult> search(SearchSpec spec, {required int offset, required int limit});
  Future<FacetOptions> facets(SearchSpec spec);
  Future<List<String>> suggestions(SearchSpec spec, {int limit = 5});
  Future<RateRecord?> get(RateKey key);
  Future<List<RateRecord>> related(RateKey key);
}
abstract interface class BillingRepository {
  Future<BillSnapshot> saveOrReuse(BillDraft draft, String sessionId);
  Future<BillSnapshot?> get(String id);
  Future<List<BillSnapshot>> search(String query, int offset, int limit);
  Future<void> delete(String id);
}
abstract interface class ReportService {
  Future<ReportArtifact> pdf(BillSnapshot snapshot);
  Future<ReportArtifact> docx(BillSnapshot snapshot);
  String plainText(BillSnapshot snapshot);
}
abstract interface class SourceVault {
  Future<Uint8List> read(String sha256);
  Future<void> put(String sha256, Uint8List bytes);
  Future<bool> exists(String sha256);
}
```
Contracts are illustrative Dart signatures, not a compiled app. Concrete types live in feature domain files; typed failures (`invalidInput`, `sourceMissing`, `storageFull`, `corruptBackup`, `unsupportedPlatform`, `cancelled`, `permissionDenied`) map to readable English messages. Async controller state is immutable: loading/data/error, query/filter generation, result count, offset, selected doc, last action status. Never report success until underlying storage/OS request returns; distinguish print request from confirmed physical printing.

## 3. Database
Use implementation/schema.sql as executable reference and translate to Drift tables/migrations. Foreign keys ON for every connection. SQLite native WAL where appropriate, single writer, transactions for seed/import/billing/favourite operations. Web use tested compatible journal mode. SQL migrations versioned and tested from each released schema; preserve old data. Source PDFs keyed by SHA-256 in vault; document metadata references hash. Store raw rate strings and parsed integer PKR; bill values stored in integer paisa, quantity and percent as canonical decimal strings, frozen snapshot JSON. Validate JSON in application. FTS index uses rate rowid; rebuild from approved records after import/restore, or maintain transactionally by triggers. If unavailable, fallback exact scan. Include pages text (one per page). DB indexes for document/town/circle/classification/location/unit, serial, conversion flag, bill timestamp, page. Seed manifest verifies 2,334 rows, contiguous serials, 253 page entries and counts by town/unit/classification; load in one transaction. No data mutation from search. Retain archived source documents referenced by bills or favourites. For deletion of unreferenced uploads confirm and remove vault only after DB commit and reference check.

## 4. Search algorithm and UI
`SearchSpec`: document scope (active version for normal search; explicit All versions only if introduced with clear badges), tab, text, town, circle, classification, location, unit, square, killa, khasra, serial, page, conversionOnly, sort, limit. Filter order town → circle → classification → location → unit. On parent change recompute descendants left-to-right using approved rows matching earlier selections; invalid selection reset to All; no options from other towns. For Search/Conversion default MC; Reset restores default; Saved/Recent show all towns by default. Preserve raw revenue-circle variants in dropdown; alias search doesn't merge administrative records. All Towns allowed. Conversion flag restricts suggestions and rows (and optionally facets, consistently). Empty query returns eligible rows. V2 query/scope reset on tab switch; detail return preserves search position. Filter options sorted alphabetically; no stale results.

Normalise search copy only: lower case, trim, collapse whitespace, strip punctuation where safe, comma-free numeric rate, preserve identifier separators for field parsing. English aliases: Gijyani/Gijiani/Gajyani, Murad/Muraad, Sarsahi/Sarsai, murabba/square, mouza/revenue circle; verify against data and keep original spellings visible. Support `13/G`, `13G`, `Chak No. 13 Gijyani`, `15 / G`; avoid collapsing distinct mouzas. Parse explicit `SR 68`, `#68`, `serial:68`, `page 14`, `square 16`, `killa 12`, `khasra 8/1`. Khasra exact string token; numeric killa/square membership in semicolon/comma-delimited values and inclusive ranges. Do not parse date-like or malformed values into speculative ranges; exact raw lookup and warning. Multiple square/killa values are independent candidate filters, not proof of pairing. Bare numeric query includes exact serial/rate and token matches; explicit fields exact. Multiple free tokens AND; matching substrings across row's combined normalised fields or space-stripped equivalents. FTS5 prefix search with escaped tokens improves candidates but must not omit substring matches (use fallback SQL scan/union); no raw MATCH expression from user. One character starts live search; debounce 100 ms and drop stale requests. Typo-tolerant suggestions optional when no exact candidates; never auto-replace query or select a rate. V2 relevance weights: area matches +4, area prefix +3, then other fields; exact serial gets priority; stable tie serial then doc ID. Sort rate numeric ascending/descending in PKR as printed, label different units incomparable; no implicit conversion. Default relevance, 30 rows first, Load more adds 30, count total. Highlight literal matched terms, escape display. Suggestions up to five from eligible area/circle/classification/location/unit/chak tokens and quick keywords; prefer prefix, then shorter string, stable tie; selecting sets query. Use typed filters, not string concatenation SQL.

## 5. Source detail and related records
Rate card displays circle/town, property description, badges for classification/location/unit/conversion, PKR and source page/SR; actions detail, calculate, favourite and PDF page. Detail: all 14 source fields, full source metadata, original page, copy reference, related rows (same normalised town, circle, property, classification, location, square, killa, khasra and same document). Do not deduplicate similar printed rows. `Use` switches exact related row, resets quantity to 1, clears optional fee inputs and draft identity (warn if unsaved edits); never convert rate or combine rows. Warn when units differ or identifiers have multiple ranges; keep original row. Missing source PDF prevents verification and shows error; no silent fallback to unrelated active upload.

## 6. Calculation and history
Fields: quantity positive decimal (proposed up to 6 fractional digits, no exponent, max computed value must fit signed 64-bit paisa), fee percentage optional decimal 0–100 (up to 6 fractional digits), rule reference required when percentage is nonblank, optional applicant/file reference. Quantity defaults 1. Zero fee percentage valid only with reference. Reject negatives, NaN, infinity, invalid decimals, overflow. No structure-rate addition. Use rational/fixed-point arithmetic: exact land PKR = quantity × printed DC rate; exact fee PKR = exact land × percentage / 100. Proposed round half-up once to paisa separately for displayed/stored totals; confirm departmental policy before production. Report shows same stored totals; no recalculation on export. Blank pct => null fee, not 0. Do not allow a calculated fee to be labelled official.

`saveOrReuse` validates draft and creates UUID + UTC timestamp, record snapshot, canonical input strings, paisa totals, source hash and session key; database unique(session_id, input_fingerprint) prevents duplicates on repeated save/export of same active calculation. Reopen saved bill uses existing ID and same timestamp; edited values create new snapshot with new session/fingerprint and optional previous ID. Transaction commits before export; disable concurrent actions or share same pending Future. Explicit Save, PDF, DOCX, Print, Copy Summary, WhatsApp, Share File all persist validated calculation (as V2). Cancelled share does not delete saved record. History shows newest first, search caseRef/property/town/circle/date/SR/amount; open read-only snapshot with edit-as-new and re-export. Delete only confirmed; no cascade into source. V2 history-only JSON export kept; optional import validates legacy record identity and duplicate keys, stages review before insertion, rejects tampered money or missing source. Recent records tracked on detail open; max 50, MRU; favourites toggled on exact key.

## 7. Report renderer
Shared `ReportModel.fromSnapshot` provides ordered fields, notes, display amounts and date/time. PDF uses embedded permitted font, true text, A4 margins ≥15 mm, header ≥16 pt and every other visible text ≥12 pt including footer/page number. Table column headings `Alignment.center`, repeated on each page, body labels left and amounts right, wrap content; use continuation rows or landscape if necessary; never shrink below 12 pt. No truncation; source hash can wrap. PDF pages numbered, disclaimer visible. DOCX valid OPC ZIP with `[Content_Types].xml`, `_rels/.rels`, `word/document.xml` and relationships/styles as needed; UTF-8 escaped XML, A4, editable table, same date/time and field order. Test opens in Word/LibreOffice. Suggested filename `DC-Smart-SR319-2026-12-13-<short-id>.pdf` (machine filename ISO allowed; human report date fixed). Print uses exact PDF bytes, native dialog or fallback save. Share uses generated PDF with platform capability check; WhatsApp text opens explicit URL or native share; PDF attachment via native file share only if supported, otherwise save and instruct user to attach. Copy reference not a billing save; Copy Summary is. Report storage temp cleaned after action when safe. File save errors surfaced; no false delivery claim.

## 8. PDF and import pipeline
Native picker + web bytes adapter. Check PDF signature, safe filename, proposed limits 100 MB/2,000 pages with clear error; never rely on extension. SHA-256 original bytes; store immutable source. For current seed use extracted JSON + PDF; for new uploads extract page text and word boxes (not flat lines alone). Detect table header labels and positions per page; use cell boundaries and row baselines to join wrapped cells; discard repeated headers/footer/watermark by geometry not global word deletion; preserve raw text and page/serial, validate 14 fields, positive serial, legal unit vocabulary (unknown unit flagged), numeric amounts and metadata. Check missing/duplicate serials against document sequence; no auto-correction of rates. Detect scanned/no-text pages and unsupported layouts; OCR adapter must emit text boxes with confidence, flag low confidence and require manual review. Preview source page with extracted row, issue list, counts, corrections audit (raw preserved); approval mandatory before activation. Atomic publish after file and data validation. Unknown layout may be indexed for full text only; no unsupported PDF silently becomes a rate library. Text search case-insensitive AND tokens per page, count and snippet, open extracted full text and exact original page. Active text PDF independent of active rate Gazette; reset to seed available. Import progress/cancel; failures leave previous library intact. Verify every row against original before production billing use.

## 9. Backup and restore protocol
Archive `.dcbackup` (ZIP) containing `manifest.json`, consistent `database.sqlite`, `pdfs/<sha256>.pdf`; optional logical export for cross-platform web/native when SQLite file export differs, same schema and validated records. Manifest version, schema version, app version, UTC createdAt, entry sizes/SHA-256, doc/record/bill counts; no absolute paths. Full backup includes history, favourites, recent, settings, pages, versions, source PDFs, import issues; FTS rebuildable. No temporary exports included. Verify backup by reading archive and integrity checks before telling user success. Store to user-selected location; warning plaintext may contain personal references. Restore rejects unknown future schema, traversal, duplicate names, excessive size, mismatched hash, malformed DB, missing docs; stage isolated, migrate supported older version, preview counts and dates, require confirmation, create and verify pre-restore backup, switch DB/vault atomically with recovery journal, roll back on failure. Web stage new database generation and pointer transaction; if unavailable fail closed, no partial restore. Manual transfer between devices supported; not live sync. Settings exposes Create backup, Restore backup, Export history JSON, last successful backup time and destination (if available). No automatic cloud transfer.

## 10. Implementation sequence and tests
1. Pin Flutter SDK and platform spike: Android/Windows SQLite FTS5, PDF viewing, PDF/DOCX, print/share; record actual supported capabilities.
2. Implement migrations, seed and fixtures; validate counts/hash/row mapping and persistent data.
3. Implement search/filter/use cases and unit/repository tests; then adaptive UI with baseline screenshots.
4. Detail, calculator, saved/recent and immutable history; tests for decimals, duplicate actions and error states.
5. Reports, print/share, theme and settings; verify PDF font sizes/centred headings and real DOCX.
6. PDF import/versioning and backup/restore; interruption/corruption tests.
7. Android/Windows integration tests; then iOS/macOS/Linux/web parity, native toolchain builds and device acceptance. Do not sign off target that fails a gate. See test plan. CI: `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test`, platform-specific `flutter build` and integration tests. Commit lockfile and migration fixtures.
