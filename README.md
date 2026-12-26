# BillBox — Smart Household Bill Management (`test-1`)

Offline-first Material 3 **Flutter** application for managing household bills, recurring payments, receipt & warranty vault, smart due-date reminders, OCR text auto-fill, monthly/yearly analytics, and deadline calendar.

## Repository Layout

- `Source-Code/` — Flutter & Dart mobile/web application (`pubspec.yaml`, `lib/`, `test/`).
- `.github/workflows/build-apk.yml` — GitHub Actions workflow that runs `flutter analyze`, `flutter test`, and builds `apk/billbox-1.0.0.apk`.
- `apk/` — Release APK/AAB output directory.
- `assets/screenshots/` — Application screenshots.
- `setup/` — Commit progression agent skill (`commit-progression-changelog-builder`), `AGENTS.md`, `COMMIT_COMMAND.md`, and Windows keylogger.
- `IMPLEMENTATION_PLAN.md` — BillBox implementation plan and milestone breakdown.
- `CHANGELOG.md` — Commit-by-commit progression changelog.

## Build Release APK (Cloud — GitHub Actions)

Every push to `main` automatically builds **`billbox-1.0.0.apk`**. Download it from:

**GitHub Repo → Actions → Build BillBox Android APK → Artifacts → `billbox-1.0.0-apk`**
