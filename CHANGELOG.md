# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [7f0ff68] - 2026-12-26 14:11:59 IST

- **Progression**: `252f152` --> `7ec3580` --> `7f0ff68`
- **Old Commit Hash**: `252f152`
- **New Commit Hash**: `7f0ff68`
- **Timestamp (IST)**: `2026-12-26 14:11:59 IST`
- **Commit Message**: `fix(build): remove duplicate BillItem params, fix lints include, and pass all 17 tests`

### Progression Summary
Removed duplicate required createdAt and updatedAt constructor parameters in Source-Code/lib/data/models/bill_item.dart that blocked compilation in CI.
Fixed analysis_options.yaml include path from package:flutter_lints/flutter_lints.yaml to package:flutter_lints/flutter.yaml.
Replaced deprecated DropdownButtonFormField value with initialValue + ValueKey in add_edit_bill_screen.dart and removed 7 unnecessary dart:ui imports.
Updated test/widgets/bill_flow_test.dart to scroll lazy ListView items and verified locally with Flutter 3.50.4 (17/17 tests passed).

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files present.
Per setup/README.md, no keylogger activity was invented for this changelog entry.

---

## [252f152] - 2026-12-26 10:17:21 IST

- **Progression**: `d69d4b5` --> `f7075aa` --> `252f152`
- **Old Commit Hash**: `d69d4b5`
- **New Commit Hash**: `252f152`
- **Timestamp (IST)**: `2026-12-26 10:17:21 IST`
- **Commit Message**: `ci(android): add GitHub Actions workflow to build BillBox release APK`

### Progression Summary
Added .github/workflows/build-apk.yml to build apk/billbox-1.0.0.apk on GitHub Actions ubuntu-latest runners using JDK 17 and Flutter stable.
Generates android/ and web/ platform scaffolding automatically if missing and removes boilerplate test/widget_test.dart before running tests.
Runs flutter pub get, flutter analyze, flutter test, and flutter build apk --release, then uploads billbox-1.0.0-apk as a 30-day downloadable artifact.
Used cloud CI instead of local SDK install because current local download speed (~55 KB/s) made multi-GB local downloads impractical.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files present.
Per setup/README.md, no keylogger activity was invented for this changelog entry.

---

## [d69d4b5] - 2026-12-24 10:45:32 IST

- **Progression**: `af230f2` --> `aad8ce7` --> `d69d4b5`
- **Old Commit Hash**: `af230f2`
- **New Commit Hash**: `d69d4b5`
- **Timestamp (IST)**: `2026-12-24 10:45:32 IST`
- **Commit Message**: `feat(smart): add reminders, OCR scanner, analytics, anomaly flags, calendar, and profile settings`

### Progression Summary
Added ReminderService (7/3/1-day and overdue alerts), BillScannerService (pure-Dart OCR text parser with review/auto-fill sheet), and AnalyticsService (6-month series, yearly summary, highest category, high-bill anomaly detection).
Added CalendarScreen with monthly deadline grid, overdue/upcoming/paid indicators, day-level drilldown, and monthly/yearly summaries accessible from Home and Insights.
Extended AppSettings, SettingsController, and SettingsScreen with editable local Household Profile, smart reminder toggles (7d/3d/1d + overdue), and high-bill alert thresholds.
Added unit tests in Source-Code/test/services/smart_features_test.dart; flutter analyze/test and screenshot capture could not run in this environment because Flutter SDK is not installed (screenshot not captured).

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files present.
Per setup/README.md, no keylogger activity was invented for this changelog entry.

---

## [af230f2] - 2026-12-23 19:33:33 IST

- **Progression**: `0bc95d4` --> `af230f2`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `af230f2`
- **Timestamp (IST)**: `2026-12-23 19:33:33 IST`
- **Commit Message**: `feat(billbox): implement M1-M4 offline shell, theme, persistence, payments, and tests`

### Progression Summary
Added IMPLEMENTATION_PLAN.md and scaffolded the offline-first BillBox Flutter app under Source-Code/ with Material 3 light/dark themes (deep teal, white, indigo) and default ₹ INR currency.
Implemented the 4-tab navigation shell (Home, Bills, Vault, Insights), all 7 screens (Dashboard, Bills list, Add/Edit Bill, Bill Details, Vault, Insights, Settings), and 5 reusable widgets.
Added BillItem, PaymentRecord, AppSettings, abstract BillRepository, shared_preferences LocalBillRepository, duplicate-guarded payment history, monthly expense metrics, recurring cycle scheduling, and 7 household categories.
Added unit and widget tests under Source-Code/test/; flutter analyze/test and screenshot capture could not run in this environment because Flutter SDK is not installed (screenshot not captured).

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files present.
Per setup/README.md, no keylogger activity was invented for this changelog entry.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
