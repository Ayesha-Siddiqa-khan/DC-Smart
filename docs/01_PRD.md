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
