# Product Requirements Document (PRD)
DC Smart – Property Valuation & Billing | v1.0 | 13 12 2026

## 1. Purpose and users
Enable a billing clerk to locate the exact published property rate, inspect the original Gazette entry, calculate a land valuation and an optional verified fee, preserve the calculation and export/share it. Primary user: Municipal Committee Chishtian billing clerk. Secondary: Tehsil Council and Dahranwala staff; future Punjab districts via versioned Gazette imports. Success: no manual page hunting for known records, no silent unit substitution, and reproducible historical reports.

## 2. Binding conventions
English-only UI, search hints, system messages and generated reports; UK spelling. Preserve original source spelling and original PDF. Date display `dd MM yyyy` (13 12 2026); time `hh:mm a` (10:30 AM); internal ISO UTC with Asia/Karachi display. PKR with comma grouping and up to two decimals. All generated PDF text, including headers, tables, notes and page numbers, minimum 12 pt; all table column headings horizontally centred. A4 portrait default, landscape or additional pages if needed, never reduce font. Flutter/Dart, SQLite via Drift, local-first. Light/Dark/System theme selection persisted, with accessible contrast on every surface including dialogs. Reports remain light for printing. Green/white brand with restrained gold accents; match V2 information order and interactions. No Urdu aliases in the app, per owner override.

## 3. Functional requirements
Each ID is binding; see traceability document for source and tests.

| ID | Requirement | Acceptance condition |
|---|---|---|
| FR-01 | Seed Gazette | First launch imports 2,334 rows and 253 pages; no duplicate seed; original PDF available offline; 2026–27 source selected. |
| FR-02 | Seven existing destinations | Search rates, Conversion fee, Saved rates, Billing history, Recent, PDF text search, App plan; preserve all seven; add Settings/Backup access without removing them. |
| FR-03 | Default and dependent filters | Search/Conversion opens with Municipal Committee Chishtian. All Towns, Tehsil Council Chishtian and Town Committee Dahranwala selectable; downstream circle/classification/location/unit only from eligible records; stale selections cleared. Reset restores default for search/ conversion; Saved/Recent show all towns unless user filters. |
| FR-04 | Live keyword search | Case-insensitive AND tokens, substring/prefix, English spelling aliases, chak codes, rate numbers, SR/page/square/killa/khasra field syntax; search from first character. Show matched text safely. |
| FR-05 | Suggestions and controls | Up to five suggestions scoped to active filters and conversion mode; tap fills query; quick chips, clear, reset, keyboard Esc/Enter; relevance/serial/rate high/low; initial 30 results then Load more. |
| FR-06 | Advanced identifiers | Exact serial/page/khasra and range membership for square/killa; no invented pairings; ambiguous matches warned; keep blank identifiers as Not listed. |
| FR-07 | Rate details | Display full property description, town, circle, classification, location, square, killa, khasra, printed DC/structure rates, unit, source year, page/SR, source PDF and copy reference. Related rows matching descriptors; Use selects exact published row. |
| FR-08 | Conversion fee mode | Only explicit Conversion Fee-labelled rows (44 in baseline). Also checkbox in normal search. No implication that every commercial record is a conversion-fee rate. |
| FR-09 | Calculator | Quantity > 0 in selected published unit, optional applicant/file reference, optional verified percentage 0–100 and rule reference required if entered. Land value = quantity × rate; fee = land value × percentage / 100. No structure charge, default percentage, implied conversions or legal certification. |
| FR-10 | Saved rates and Recent | Toggle favourites; persist across restart; recently viewed deduplicated MRU maximum 50; reopen; independent from billing history. |
| FR-11 | Billing history | Explicit Save and every successful validated report action persist an immutable snapshot before export. Identical repeated actions on same active snapshot do not duplicate it. Search by reference, date, property, town, SR, values; reopen, re-export, copy and delete after confirmation. Changing input creates new snapshot. |
| FR-12 | PDF export | Genuine selectable-text A4 PDF report, 12 pt minimum, centre-aligned table headings, repeated headings on page breaks, no clipping, source and disclaimer. Offline. |
| FR-13 | Word export | Genuine editable DOCX (OOXML), same report content; never HTML renamed .docx. |
| FR-14 | Print | Preview exact PDF export; native print dialog or save/open PDF fallback if unavailable. No false successful-print claims. |
| FR-15 | Sharing | Copy report/reference; WhatsApp text via share/deep link; native PDF file share where supported; otherwise save PDF and instruct manual attachment. Confirm disclosure of applicant reference before external sharing. |
| FR-16 | Original PDF and text search | View original document at exact page, zoom/scroll and page navigation; full-page text search with matching page, excerpt, open extracted text and open original. Embedded seed works offline. |
| FR-17 | PDF upload | Local PDF picker; progress and cancel, validate type/size and page count; index full text for uploaded PDF, preserve existing rate library; switching active PDF for text search must never change the source of a rate. |
| FR-18 | Structured import/versioning | New Gazette uploads can be previewed and mapped to schema using layout parser; scanned PDFs require OCR/review; validate all rows, metadata and anomalies; explicit approval and atomic publish; versions never overwrite old history. Unknown layout remains text-search-only until approved. |
| FR-19 | Full backup/restore | Export all SQLite data, source PDFs, settings, history, favourites, page text and import metadata; restore validates manifest/checksums/schema; preview, confirm, pre-restore backup and atomic replace. Also retain V2 history-only JSON export and optional V2 legacy import. |
| FR-20 | Themes and settings | Explicit Light/Dark/System; theme persisted. Date/time and language fixed, no alternative locale option; settings display versions, storage and backup tools. |
| FR-21 | Multi-platform | Responsive Android/iOS/Windows/macOS/Linux/web; same logical screens and functions, platform adapters for DB, files, printing/sharing. No separate feature sets except capability fallbacks disclosed to user. |
| FR-22 | Source safety | Read-only source records, version/hash/page/SR on every report, no fabricated rate or rounding of source. Preserve discrepancy warnings and raw strings. |
| FR-23 | Data integrity and privacy | Local DB transactions, integrity checks, migrations, durable history, no telemetry/automatic upload; deletion and restore confirmations; private storage; explicit share; no claim of encryption unless implemented/tested. |

## 4. Screens and workflows
Launch → seed/check DB → Search rates (default MC). Desktop left navigation + filters + result grid/list, right detail drawer/dialog; phone compact navigation and collapsible filters, same logical screen order. Search → choose exact row → detail → verify original page → select related published unit if necessary → calculator → Save/Export/Print/Share → Billing history. Recent means viewed records, not calculated bills. Saved rates means favourites. PDF viewer/source library separate from rate search. App plan remains an English help page with search examples, calculation limitations and architecture summary; do not replace with unrelated dashboard.

## 5. Reports
Title DC Smart, subtitle Valuation worksheet — estimate, not an approved bill. Date/time, applicant/file reference if supplied, source name/district/tehsil/year/hash (full hash or reference appendix), town/circle/property/classification/location, square/killa/khasra, SR/page, DC rate/unit, structure rate as printed (not included), quantity, total land value, verified percentage/rule and fee if supplied. No fee when blank. Include discrepancy/ambiguity notes where applicable. Headers centred; body amounts right-aligned, long descriptions wrapped. Use the same immutable snapshot for every format. No government logo, signature or approval implication without authority.

## 6. Non-functional acceptance targets (proposed)
Warm local search p95 ≤150 ms on a representative mid-range Android phone and Windows PC for seed data, suggestions ≤150 ms; debounce 100 ms; loading indicator on longer work, cancel import; avoid blocking UI. Cold launch after seed ≤3 s target. Offline core search, PDF view, calculations, exports and history. Native OS printing/sharing and external WhatsApp may require services/network. WCAG AA text contrast target (4.5:1 normal text), keyboard navigation on desktop, text scaling to 200%, no overflow at 320 logical px. Device testing required; these are targets, not measured results.

## 7. Out of scope / explicit choices
No cloud sync, authentication, automated legal fee decisions, e-Stamping submission, payment collection, arbitrary unit conversion, official tax/bill issuance, AI service, background upload. New OCR engine selection pending platform feasibility. Android/Windows first, remaining platforms staged but planned from outset; web SQLite persistence is browser-dependent. Full backup should be portable across platforms; a user must initiate restore. All additions beyond V2 are enumerated above and in audit. Owner acceptance of release platform order, app name spelling and rounding policy required before production.


---

# High-Level Design (HLD)
DC Smart | v1.0 | 13 12 2026

## 1. Architecture
Single Flutter codebase. Feature-first presentation with Riverpod state, application use cases, pure Dart domain (search specification, rate snapshot, money rules), repository interfaces, data implementations with Drift SQLite and platform adapters. Dependencies point inward; domain does not import Flutter, filesystem or plugin APIs. No HTTP backend. Source PDF vault and database are local. All report actions use one immutable snapshot; never calculate separately in each exporter.

```mermaid
flowchart TD
 UI[Adaptive Flutter UI] --> UC[Use cases / Riverpod controllers]
 UC --> DOM[Domain: search, fee, report rules]
 UC --> REPO[Repository interfaces]
 REPO --> DB[(Drift / SQLite + FTS5)]
 REPO --> VAULT[Source PDF vault]
 UC --> IMP[Import and validation worker]
 IMP --> DB
 IMP --> VAULT
 UC --> REP[PDF / DOCX renderers]
 REP --> OS[Save / print / share adapters]
 UC --> BK[Backup / restore coordinator]
 BK --> DB
 BK --> VAULT
```

## 2. Platform strategy
| Platform | Database / vault | Files, output and navigation |
|---|---|---|
| Android/iOS | Drift native SQLite, app-private storage | Native picker, share sheet, print service, compact layout. iOS builds on macOS/Xcode. |
| Windows/macOS/Linux | Drift native SQLite, application support dir | Save dialog, desktop print, OS share only where supported; WhatsApp text/open URL or manual PDF attachment; keyboard and mouse. |
| Web | Drift SQLite WASM with supported persistent storage (OPFS or tested fallback); PDF blobs in same durable vault abstraction | Browser upload/download, PDF preview/print, Web Share if supported over secure context; manual download fallback. No filesystem path assumptions. Warn when persistence unavailable/private/evictable; require backup. |

Target Android and Windows first, then iOS/macOS/Linux/web after release gates. Same use cases and data contracts. Conditional imports avoid dart:io on web. Native build/toolchain and package support tested per platform; SQLite FTS5 capability tested at runtime/build time; if unavailable use safe normalised SQL scan with same results, not a broken search. Web must pass reload/storage quota and offline caching tests before release. No cross-device sync; portable backups only.

## 3. Proposed stack and dependency policy
Flutter stable and Dart bundled SDK pinned in CI; Material 3; flutter_riverpod; drift + drift_dev/build_runner, sqlite3/native or Drift web WASM; file_picker; path_provider on native; pdfrx for PDF viewer/extraction candidate; pdf + printing for export/print; share_plus and url_launcher for share; intl for formatting; timezone for Asia/Karachi; crypto for hashes; archive for backup and OOXML; decimal or fixed-point/rational arithmetic; uuid. DOCX uses a tested OOXML renderer or verified package behind adapter. OCR/layout parser is a separately tested adapter, not assumed portable. Pin versions after native/web spike; commit pubspec.lock; review licences and platform minimums. Bundle permitted fonts for offline generation; no font download at report time. Never ship CDN dependencies for offline core.

## 4. Data ownership
Gazette documents have UUID, SHA-256, year, effective and printed dates, district/tehsil, source filename, byte length, page count, import state and version. Row key (document_id, serial); page key (document_id, page_no). Source files content-addressed and immutable; per-Gazette current selection explicit, not inferred from year alone. Billing snapshots retain full source fields and calculated amounts, even after active Gazette changes. History and favourites separate. Import staging and audit issues recorded; no partial data visible as active. Search index rebuildable from approved rows. Schema in implementation/schema.sql.

## 5. Key flows
**Launch:** open DB, foreign keys on, migration transaction, integrity/capability checks; seed only if hash absent, validate manifest then atomically set active ID. Error screen with retry/restore, no silent reset.
**Search:** controller captures filter/query and request generation, debounces, repo computes facets and matches, stale async responses discarded. SQL exact fields + candidate index + deterministic final matcher. Suggestions use scoped eligible rows. All matching rows sorted before pagination. Use isolate/native worker for expensive parsing, web worker if supported.
**Import:** pick → copy temp → hash/type/size validation → extract pages/text/coordinates → candidate row mapping → review anomalies and metadata → explicit approval → atomic publish. Unsupported/scanned layout kept as text-only or blocked pending OCR; never invent rates. File vault finalisation before transaction, orphan cleanup on recovery. Duplicate hash reuses document with confirmation. Previous versions retained.
**Report:** validate selected row/unit and inputs → create/reuse immutable snapshot in transaction → persist → generate PDF/DOCX/copy/print/share. If save fails show failure, allow clearly labelled unsaved export only after confirmation; never claim history exists. Export cancel leaves saved snapshot. Reopen uses snapshot, not current rate.
**Backup:** acquire application-wide write barrier, checkpoint/consistent SQLite backup, include immutable source files and manifest; write temporary archive, verify and rename/save; release barrier. Restore staging → validate archive paths, limits, manifest, schema, checksums, DB integrity + foreign keys + referenced PDFs → show preview → backup existing state → close DB → swap staged vault/DB with recovery journal → reopen/migrate/rebuild FTS → verify or roll back. Web uses staged logical generation switch if atomic directory rename unavailable. Never merge by default.

## 6. UI architecture
Use LayoutBuilder width not device names: <600 compact; 600–1023 medium; ≥1024 wide. V2 green header, document/year badge, PDF/upload controls, 7 destinations, filter sidebar on wide, expandable panel on compact, query/suggestions, count/sort, cards with rate and actions. Detail dialog/drawer scrollable and accessible, full screen on narrow. Settings visible from app bar; theme tokens for all components, no hardcoded black/white modal surfaces. Focus restore, keyboard tab order, Enter/Esc, no clipped tables. Printed output independent of theme.

## 7. Security, failure modes and operations
Treat PDFs, filenames, backup archives and search text as untrusted. Bound parsing time/size; isolate PDF/OCR; no scripts/attachments from PDF executed; parameterised SQL, escape FTS queries and XML; avoid path traversal/zip bombs; app-private storage, no automatic network calls for search/exports. Do not include applicant data in diagnostic logs; clear temporary output; user confirmation before deleting history or sharing. No encryption claim; OS storage protections differ, optional password-encrypted backup is a separate owner decision, plaintext backup warning required. Database migrations forward-only with backup and transactional rollback; explicit schema version in manifest. Record errors with non-sensitive IDs. Test interrupted import, storage full, permission denied, unavailable printer/share, corrupt DB, old backup, cancelled file pick, missing PDF and invalid data. No loss of previous approved data on failure.

## 8. Technical references (checked 13 12 2026)
- Flutter supported targets: https://docs.flutter.dev/reference/supported-platforms
- Platform integration: https://docs.flutter.dev/platform-integration
- Desktop: https://docs.flutter.dev/platform-integration/desktop
- PDF viewer/extraction candidate: https://pub.dev/packages/pdfrx
- File picker: https://pub.dev/packages/file_picker
- Printing: https://pub.dev/packages/printing
- Drift: https://drift.simonbinder.eu/ (implementation spike required)
- SQLite FTS5: https://sqlite.org/fts5.html (implementation spike required)
These are architecture choices, not claims that all plugin functionality has been validated on all platforms.


---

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


---

# Baseline Traceability and Acceptance Test Plan
DC Smart | v1.0 | 13 12 2026

## 1. Evidence and verification level
The supplied V2 HTML is the source of functional parity, not a claim that its behaviour is perfect. Static inspection of its JavaScript and embedded data was performed. Embedded PDF bytes equal the supplied source PDF by SHA-256. All 2,334 serials are contiguous and unique; 253 page texts, 44 explicit conversion rows. The included SQL schema was exercised against the full extracted dataset, including FTS and integrity checks. No Flutter implementation, runtime browser re-test or device test has been performed for this specification. Individual rates must still be checked against the source before official billing.

## 2. Feature-by-feature mapping
| Requirement | V2 evidence / owner instruction | Flutter acceptance test | Status |
|---|---|---|---|
| FR-01 | RAW, PAGES, PDF64 | T01 | Preserve |
| FR-02 | seven data-tab buttons | T02 | Preserve |
| FR-03 | DEFAULT_TOWN, cascade, clearFilters | T03–T05 | Preserve |
| FR-04 | norm, parse, matches | T06–T08 | Preserve English; remove Urdu aliases |
| FR-05 | suggest, score, render, limit | T09 | Preserve |
| FR-06 | inRange, filtered | T10 | Preserve and clarify candidate warning |
| FR-07 | card, detail, related, textReference | T11 | Preserve |
| FR-08 | conv flag, onlyconv, conversion tab | T12 | Preserve |
| FR-09 | calcNow, snapshot | T13–T15 | Preserve; exact decimal implementation |
| FR-10 | fav, rec, history | T16 | Preserve; SQLite replaces LocalStorage |
| FR-11 | persistBills, renderBills, reportAction | T17–T19 | Preserve |
| FR-12 | pdfReport | T20 | Improve per owner: 12 pt, centred headers, selectable text |
| FR-13 | docxReport | T21 | Preserve |
| FR-14 | printReport | T22 | Preserve; same PDF bytes |
| FR-15 | reportAction, copy | T23 | Preserve; OS capability fallbacks |
| FR-16 | original, openPDF, pdf tab | T24 | Preserve |
| FR-17 | file picker, external pageTexts | T25 | Preserve; offline native indexing |
| FR-18 | no structured import in V2 | T26–T28 | New: approved import/versioning |
| FR-19 | history JSON backup only | T29–T32 | New: complete restore; preserve history export |
| FR-20 | fixed light modal, no true theme switch | T33 | New: Light/Dark/System |
| FR-21 | responsive browser prototype | T34–T36 | New: native mobile/desktop + web |
| FR-22 | raw rates, related warning | T11, T14, T37 | Preserve, strengthen provenance |
| FR-23 | LocalStorage, limited failure handling | T19, T29–T32, T38 | New: durable DB and safe recovery |

## 3. Acceptance test cases (to be executed against Flutter builds)
| Test | Procedure | Expected result |
|---|---|---|
| T01 | Clean install, launch twice, count seed rows/pages/hash | 2,334 rows, serial 1–2334 once, 253 pages, original hash matches manifest |
| T02 | Open each of seven destinations | All present and functional; settings/backup accessible separately |
| T03 | Launch and Reset Search/Conversion | MC selected; 2,076 records in Search without other filters |
| T04 | Switch Town MC → TC → Dahranwala → All | 2,076 / 43 / 215 / 2,334; 23 / 7 / 10 distinct raw circle labels for individual towns; no foreign-only circle; stale choices clear |
| T05 | Select circle/classification/location/unit in sequence | Options and counts derived only from preceding eligible rows; no stale selections |
| T06 | Type `Sa` then `Sabzi Mandi`; case/spacing variants | Live result and ≤5 scoped suggestions; exact same matches for case/spacing variants |
| T07 | Search `Sabzi Commercial Marla` with All Towns; `13/G`, `15/G`, `13G`, Gijiani variants | All required terms match; alias search retains raw names; no wrong chak substitution |
| T08 | Search `SR 68`, `#68`, `page 14`, `420000` with MC | SR68 exact, page14 results only page14, numeric matches available |
| T09 | Change sort, Load more, clear query, select suggestion, switch tabs | Correct ordering, first 30 then 30 more, counts stable; scoped suggestions; reset parity |
| T10 | MC, circle 12/Gijiani, square 2, killa 15, SR137 | SR137 candidate includes 15 in 13–19; page23; no implied pairing; malformed identifiers flagged |
| T11 | Open SR316 then related SR317 | 359,375/Marla and 57,500,000/Acre, page38, exact row selection; warning; no unit conversion |
| T12 | Conversion with All Towns | 44 tagged rows, all explicitly labelled; no unrelated commercial rows |
| T13 | SR319, quantity 4, no pct | Rs 1,525,000 land value; no fee; structure excluded |
| T14 | SR319 qty4, pct10, test rule reference | Rs 152,500 fee, test input only; reference mandatory; source printed rate unchanged |
| T15 | Blank/negative/zero quantity, pct >100, missing rule, decimal/overflow | Block invalid; blank pct null; decimal half-up proposed policy; zero pct requires rule |
| T16 | Favourite/unfavourite, open 51 distinct rows, restart | Favourites persisted; Recent 50 deduplicated newest first |
| T17 | Save then PDF/DOCX on same active draft | One history entry, same ID/date/source and values across exports |
| T18 | Change quantity; change active Gazette; reopen old bill | New snapshot on edit; old bill unchanged and reproducible |
| T19 | Search/delete bill; fail storage; restart | Search correct, deletion confirmation, no false save status, history durable |
| T20 | Export short and long multipage PDF | Genuine selectable-text PDF, no text below 12 pt, centred every table heading, no clipping, DD MM YYYY / 12h |
| T21 | Export DOCX and open in Word | Genuine OOXML, editable, same values/reference/date/time, no corruption |
| T22 | Print with/without printer | Exact report preview; native dialogue or save fallback; cancellation handled |
| T23 | Share text/PDF, cancel, unsupported native share | Correct payload, user confirms personal reference; no false delivery; fallback save/manual attach |
| T24 | Offline PDF text search; open exact p38, zoom, original | Correct PDF/source page, snippet and page text available offline |
| T25 | Upload same/different PDF and cancel | Hash dedupe or text-only registration, original rate links unchanged, cancellation safe |
| T26 | Import supported table, review and approve | Exact raw rows and references, atomic approval, no duplicate IDs |
| T27 | Import scanned/unknown layout, invalid rates, broken serials | OCR/review or text-only, no active rate library before validation |
| T28 | Interrupt import or storage full | Prior version remains available, no partial active rows |
| T29 | Full backup with bills, sources, favourites, theme | Manifest/checksums verified; all DB and PDF content included; legacy JSON export retained |
| T30 | Restore on clean second device, compare counts/hashes/amounts | Same data and source PDF; manual migration works |
| T31 | Corrupt backup, path traversal, missing PDF, future version | Reject before replacing any data |
| T32 | Cancel or crash during restore; reopen | Previous data recoverable or fully restored, no partial state |
| T33 | Switch Light/Dark/System, restart, open dialog and inputs | Persistent theme, accessible contrast, no unreadable black-on-black; reports light |
| T34 | 320px phone, tablet, 1280px desktop; 200% text scale | No overflow, same controls and details, keyboard navigation |
| T35 | Android and Windows offline full workflow | Search, reports, local backup, history without internet; native limitations shown |
| T36 | iOS/macOS/Linux/web build and repeat parity; web reload/quota | Each platform meets same contract, unsupported capabilities explicit, persistent browser storage tested |
| T37 | Compare sample SR1–4, 68, 106–107, 137, 316–319 and last row with PDF | Raw rate/unit/page/SR match; anomalies never silently corrected |
| T38 | Test untrusted search/XML/ZIP, missing source, DB migration | Parameterised SQL, safe escaping, fail closed, migrations preserve data |

## 4. Release gates
G1: owner confirms name, platform rollout, reporting layout and rounding. G2: independently verify full extracted dataset against original; mark approved Gazette only after authorised review. G3: all unit/repository tests and SQL integrity checks green. G4: Android/Windows integration and owner UAT, including actual printer and WhatsApp if available. G5: each remaining platform separately passes parity, persistence, restore and OS integration tests. No release marked complete while required feature missing; update traceability when approved changes occur. Keep reference HTML, PDF hashes and test evidence in repository. Changes require PRD ID, HLD/LLD update, regression test and owner approval; never silently simplify.

## 5. Decisions not present in prototype
Staged platform priority, System theme option, generated report pagination rules, UTC/Asia-Karachi, exact decimal arithmetic/rounding proposal, private storage, import limits, atomic backup/restore and privacy safeguards are implementation decisions added to satisfy robustness. Automatic sync, official fee rule selection and production legal verification are not delivered. English-only removes Urdu query aliases; source spellings remain untouched. Full backup/restore and validated structured PDF import are new requirements, not existing V2 features.
