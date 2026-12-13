# Approvals register

Standing approvals for this project. Agents may read and append. Only the user grants, widens, renews or revokes an entry.

An approval covers its stated scope in every later session, terminal, agent and subtask until expiry or revocation. Do not ask again for something listed here as `active`.

Entry format:

| ID | Action | Scope | Destination / exposure | Granted | Expires | Status |
| -- | ------ | ----- | ---------------------- | ------- | ------- | ------ |

## Entries

| ID | Action | Scope | Destination / exposure | Granted | Expires | Status |
| -- | ------ | ----- | ---------------------- | ------- | ------- | ------ |
| A-001 | Read and revise the master policy document | `Universal_AI_Agent_Project_Setup_With_Shared_Agent_Skills final.docx` in this folder; backup allowed alongside it | Local file only, no network | 2026-12-13 | project lifetime | active |
| A-002 | Create the project policy scaffold | `AGENTS.md`, `.agent-policy/*.md` at repository root | Local files only, no network | 2026-12-13 | project lifetime | active |
| A-003 | Download Gradle 9.3.1 distribution (official source, checksum verified) and update Gradle Wrapper | `android/gradle/wrapper/gradle-wrapper.properties` and local Gradle wrapper cache; no dependency validation bypass, no unrelated SDK/package upgrades | `https://services.gradle.org/distributions/gradle-9.3.1-all.zip` (+ `.sha256`) | 2026-12-13 | project lifetime | active |
| A-004 | Upgrade AGP 9.0.1 to 9.1.1, configure wide Android SDK support, download official Android build dependencies and build release APK | `android/settings.gradle.kts`, `android/app/build.gradle.kts`, local Gradle/Maven caches | Official Google/Maven/Gradle repositories | 2026-12-13 | project lifetime | active |
| A-005 | Implement Web platform support with conditional imports, Drift WASM/IndexedDB persistence, and local WASM/worker assets | `pubspec.yaml`, `pubspec.lock`, `lib/**`, `web/**`, `test/**` | pub.dev / official Drift & sqlite3 WASM assets | 2026-12-13 | project lifetime | active |
| A-006 | Research, select, download and integrate lightweight offline OCR behind a common OCR interface with manual review/approval | `pubspec.yaml`, `pubspec.lock`, `lib/features/gazette/**`, platform channels/plugins, `test/**` | Official pub.dev / Context7 / platform OCR SDKs | 2026-12-13 | project lifetime | active |
| A-007 | Read the explicitly attached Chishtian Gazette for this filter task | Downloads/Urban_Bahawalnagar_Chishtian_2026-27.pdf | Local read only, no transmission | 2026-12-14 | this task | active |

## Revoked / expired

None.
