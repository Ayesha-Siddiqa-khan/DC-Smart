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
