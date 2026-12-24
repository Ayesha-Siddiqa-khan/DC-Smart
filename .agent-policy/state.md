# Project state — resume point

Update this file at every checkpoint and before any exit, agent switch or handoff.
Last updated: 2026-12-14

## Goal

Complete and verify **DC Smart**, a multi-platform, offline-first Flutter/Dart property valuation and billing application for Municipal Committee Chishtian (`Bahawalnagar`, FY `2026-27`), following the binding specifications in `docs/01_PRD.md`, `docs/02_HLD.md`, `docs/03_LLD.md`, and `docs/04_Traceability_and_Test_Plan.md`.

## Repository & Git status

- Project root: `E:\github\DC Smart`
- Git is initialised on branch `main`, initial project snapshot prepared for local commit.
- Policy docs intact: `AGENTS.md`, `.agent-policy/`, `Universal_AI_Agent_Project_Setup_With_Shared_Agent_Skills final.docx` (plus `.v1-backup.docx`).
- Binding docs untouched: `docs/01_PRD.md`, `docs/02_HLD.md`, `docs/03_LLD.md`, `docs/04_Traceability_and_Test_Plan.md`, `docs/DC_Smart_Complete_Specification.md`, `docs/schema.sql`, `docs/Urban_Bahawalnagar_Chishtian_2026-27.pdf`.

## Completed & verified

1. **Android release build & wide OS support (Approval `A-004`):**
   - `android/gradle/wrapper/gradle-wrapper.properties`: Gradle `9.3.1-all` with official SHA-256 `17f277867f6914d61b1aa02efab1ba7bb439ad652ca485cd8ca6842fccec6e43`.
   - `android/settings.gradle.kts`: AGP upgraded `9.0.1` → `9.1.1`.
   - `android/gradle.properties`: `kotlin.incremental=false` (fixes Windows cross-drive `C:`/`E:` Kotlin daemon cache error).
   - `android/app/build.gradle.kts`: `minSdk = 21` (Android 5.0), `targetSdk = 36` (Android 16), `multiDexEnabled = true`, ProGuard rules (`android/app/proguard-rules.pro` for ML Kit optional non-Latin classes).
   - `flutter build apk --release --no-pub`: succeeded (`96.0 MB`) → `build\app\outputs\flutter-apk\app-release.apk`.
2. **App icon & image replacement across all platforms:**
   - Source: `assets/DC Smart Municipal Billing Icon.png`.
   - Generated & replaced Android `mipmap-mdpi`/`hdpi`/`xhdpi`/`xxhdpi`/`xxxhdpi/ic_launcher.png`, Windows multi-res `windows/runner/resources/app_icon.ico` (16–256 px), and Web `web/favicon.png` + `web/icons/Icon-*.png`.
   - Registered `assets/DC Smart Municipal Billing Icon.png` in `pubspec.yaml` and replaced the `DC` badge / icon in `lib/features/shell/presentation/app_shell.dart` (AppBar, NavigationRail, Drawer header).
   - Updated `web/index.html` and `web/manifest.json` title/description/theme (`DC Smart`, `#0F6B3F`).
3. **Web platform support (Approval `A-005`):**
   - Bundled official `sqlite3.wasm` (`sqlite3-3.5.2`, 748,686 bytes) and compiled `web/drift_worker.dart` → `web/drift_worker.dart.js`.
   - Conditional imports isolating `dart:io` / `dart:ffi`: `database_connect_io.dart`/`web.dart`, `vault_store_io.dart`/`web.dart`, `seed_io.dart`/`web.dart`, `platform_backup_io.dart`/`web.dart`, `ocr_service_io.dart`/`web.dart`, and `Archive` `ZLibDecoder` in `pdf_text_extractor.dart`.
   - `flutter build web --release --no-pub`: succeeded (`Wasm dry run succeeded`) → `build\web\`.
4. **Offline OCR pipeline & review UI (Approval `A-006`):**
   - Added `google_mlkit_text_recognition: 1.0.3` for on-device Android Latin OCR; Windows uses built-in WinRT `Windows.Media.Ocr.OcrEngine`; Web exposes clean unsupported fallback.
   - `lib/features/gazette/data/ocr_service.dart` + `ocr_service_io.dart` + `ocr_service_web.dart`: page-by-page rasterisation (`Printing.raster`), progress callback, cancellation (`OcrCancelToken`), confidence indicator.
   - `lib/features/gazette/presentation/ocr_review_dialog.dart`: editable per-page review dialog; never auto-publishes OCR-extracted rates.
5. **Full 253-page / 2,334-row `GazetteTableParser` parity verified:**
   - `test/gazette_full_seed_parity_test.dart`: extracts all 2,334 rows across all 253 pages matching `seed.json` (`1..2334` contiguous, towns 2,076 / 43 / 215, 44 conversion rows, exact `page_no`, `dc_rate_raw`, `unit`, `town`).
6. **Checks & builds:**
   - `dart format .`: clean (59 files).
   - `flutter analyze --no-pub`: **No issues found!**
   - `flutter test --no-pub`: **73/73 passed!** (incl. `T16`, `T18`, `T25–T34`, `T37`, `T38`).
   - Windows release: `build\windows\x64\runner\Release\dc_smart.exe` (complete runtime directory).
   - Android release: `build\app\outputs\flutter-apk\app-release.apk` (96.0 MB).
   - Web release: `build\web\` (`index.html`, `sqlite3.wasm`, `drift_worker.dart.js`).

## Implemented vs awaiting physical device testing

- **Implemented & automated-test verified:** T01–T21, T25–T34, T37, T38 (73 passing tests across unit, repository, backup/restore, PDF/DOCX export, parser parity, responsive 200% text scaling, Light/Dark/System themes).
- **Implemented, awaiting physical device / browser runtime verification:**
  - T22 (physical printer dialogue / print job).
  - T23 (native OS share sheet & WhatsApp app deep link on physical Android/Windows).
  - T24 (live `PdfPreview` rendering in UI).
  - T35 (full offline workflow & ML Kit OCR on a physical Android device).
  - T36 (browser reload persistence & IndexedDB/OPFS verification in served `build/web`).

## Active approvals

- `A-001`..`A-006` recorded in `.agent-policy/approvals.md`.

## 2026-12-14 search and conversion filters

- The user-supplied PDF (A-007, local read completed) matches the bundled Gazette by SHA-256. All three towns and four units remain available regardless of search text and conversion eligibility. Municipal Committee Chishtian remains the default. All 44 conversion rows belong to that town and none are Sarsahi.
- Added Sirsai aliases, property keywords including Conversion, and Clear filters (keeps query and sort, all towns). Reset returns to default town with blank search. Corrected split Bahawalnagar in display headings only.
- Verified 75/75 Flutter tests, including the four-row Chak No. 13 screenshot sequence, switching towns and selecting Sirsai with zero matches. Static analysis clean. Windows release rebuilt at build/windows/x64/runner/Release/dc_smart.exe. Installed copy and installer unchanged.
- No additional runtime exception reproduced in the tested workflow. If reported again, capture the exact Windows action and message. Previous physical device checks remain open.

## 2026-12-14 conversion fees and launcher icons

- Renamed the chip and keyword to Conversion fees. Singular, plural and older phrases with "only" use the published fee flag. Merged Chak No .13 / No. 13 filter spelling. When entering conversion search, a blocking unit is cleared with a notice if other units match. Explicit subsequent unit choices are respected.
- 76 Flutter tests passed including the screenshot filters (SR 318, 319, 399, 400), all-town fee searches and SR 316. Dart analysis clean. Windows release built.
- User chose repository-only changes. Left the desktop, Start menu, installed app and running process alone. Regenerated Android, Web and Windows icons via tools/Convert-LauncherIcons.ps1 from the supplied PNG. Updated dist/windows/dc_smart.iss shortcut icon references. Existing Setup.exe was not rebuilt.
- Re-linked a separate Windows runner at build/DC Smart/dc_smart.exe. Verified all ten icon frames embedded, current app.so, and build/DC Smart.lnk target and dedicated ICO. No desktop shortcut inspection or outside-repo changes authorized. Rebuild the installer separately when allowed.
2026-12-14 follow-up diagnosis — Sirsai selected while Conversion fees is active yields zero. Verified Main Road SR 318/399 Acre and 319/400 Marla. All units restores four results. The automatic unit reset runs only on entering conversion mode. No application changes for this explanation.
2026-12-14 initial Git snapshot — include app, tests, policy, source documents, bundled runtime assets and installer definition. Exclude local reports, backup copies and built installers. Local commit requested, no push.

## User-selected rate Gazette and default town

- Supersedes the fixed Chishtian default. Settings and backup → Active Gazette → Import Gazette PDF reads a downloaded local PDF, requires review, then activates it. Rate Gazette switches between approved libraries. Default town is stored per document and restored for both search tabs and Reset. First use shows All towns. Temporary filters do not overwrite the default.
- Startup seeding now preserves the active document. PDF import handles ASCII85/Flate and listed multi-word towns, reads district metadata, retains original files, and can promote a text-only copy after approval. Imported source previews use the active PDF. Web vault persists in the local database.
- Verified the bundled PDF with 2,334 rows, a different two-town test PDF, restart and switching, 80 passing Flutter tests, clean Dart analysis and successful Windows release. Refreshed build/DC Smart and verified the repository shortcut. No external installation, commit or push requested. Supported Gazette table layouts only. Browser reload and physical device tests pending.
- Web release build and Wasm dry run succeeded. Browser persistence verified at the storage layer only.

## Mobile developer profile

- Native mobile app bar eye opens About the Developer with user-supplied public contact details. Scrollable, selectable contact text and Close. Compact headers omit the logo below 380 logical pixels. Search result count wraps at large text sizes.
- 81 tests passed including the 320px 200% text dialog test. Targeted analysis clean. Android release APK built at build/app/outputs/flutter-apk/app-release.apk using existing debug signing. No physical phone or iOS build tested.

## 2026-12-25 full-height search results

- Search and Conversion fee tabs: the filter panel closes after any filter choice, Clear filters, Reset or typing. Active filters show as removable chips.
- Typed text with no match inside the filters now shows matches from all towns, with a notice. Explicit filter choices are not widened.
- 83 tests passed, analysis clean. Release builds not rebuilt. User's screenshot showed PlotMetric Lite, which is not in this repository; confirm the intended app.
- Reports to the user are in English.

## 2026-12-25 filter drop-down revision (supersedes auto-close and chips above)

- Row count, sort menu and Filters/Hide filters share one toolbar row. Active-filter chips removed; the closed button shows the count, e.g. "Filters (2)".
- The panel stays open while choosing and closes on Done, Hide filters or typing a search.
- 83 tests passed, analysis clean, Android release APK rebuilt (not installed or tried on the phone). Windows and Web builds not rebuilt.
- The user's last message ended mid-sentence ("another thing, do it like this..."); awaiting the rest.

## 2026-12-25 Clear data in Settings

- New "Clear data" card: confirms, then removes all Gazettes, rates, pages, saved and recent rates and default towns. Billing history is kept unless its checkbox is ticked. A `gazette_cleared` setting stops the bundled Gazette reseeding. PDF copies in the vault are not deleted.
- With no active Gazette, "Restore built-in Gazette" appears (not covered by a test).
- 85 tests passed, analysis clean.
- User instruction: do not run builds; the user builds. The APK from earlier today predates this change.

## 2026-12-25 no built-in Gazette (user instruction; supersedes bundled seed in docs/ and "Restore built-in Gazette" above)

- pubspec no longer ships assets/gazette/. Startup no longer seeds; a fresh install is empty and each user imports their own PDF. Restore button, gazette_cleared setting and bundled-PDF special cases removed.
- The files under assets/gazette/ and SeedService remain as test fixtures only.
- Existing installations keep their stored data until Clear data or uninstall.
- 85 tests passed, analysis clean. No build made; user builds, ideally after `flutter clean` so stale assets are not packaged.
- docs/ (binding specs) not edited.

## 2026-12-25 back button, PDF sharing, search and importer fixes

- System back returns to the previous page (pages stay alive, so query and filters are kept). Quick Clear filters button beside Filters.
- Share icon on each rate card, and one beside the search field for all current results; both make a PDF and open the system share sheet. Not tried on a device.
- Search rows are indexed once at library load (PC timing about 1.8 s per letter before, about 30 ms after). Misspelt words of 4+ letters match close words. Past searches are offered while the field is focused; stored in the local settings table and removed by Clear data.
- Importer fix: rightmost classification/location wins and the revenue circle no longer takes property words. Import of the fixture PDF now matches seed.json on town, circle, classification, location, unit and rate for all 2,334 rows (23 circles, previously 85). Users must Clear data and re-import, since the same PDF is skipped as a duplicate.
- Known gap: the importer does not read square/killa (786 rows) or khasra (4 rows).
- 92 tests passed, analysis clean. No build made.
- Rate list PDF (single and filtered share) is now landscape A4, 12 pt, with SR, type and DC rate on one line each. Checked from a rendered sample.
- 2026-12-25: user asked to commit and push this work to origin/main (one-time approval).
