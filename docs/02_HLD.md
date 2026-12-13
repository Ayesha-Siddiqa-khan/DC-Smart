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
