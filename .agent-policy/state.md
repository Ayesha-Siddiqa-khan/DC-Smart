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
