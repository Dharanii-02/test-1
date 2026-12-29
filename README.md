# BillBox

**Offline-first smart household bill, receipt, and warranty manager built with Flutter and Material 3.**

BillBox is a cross-platform mobile and web application (`Android` and `Web`) that helps individuals and households organize recurring utility bills, track payment deadlines, maintain local payment history, monitor appliance warranties, and review monthly and yearly spending—entirely offline with no login, backend server, or cloud account required.

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Problem Statement](#2-problem-statement)
3. [Project Objectives](#3-project-objectives)
4. [Key Features and Functionalities](#4-key-features-and-functionalities)
5. [Technology Stack](#5-technology-stack)
6. [System Requirements](#6-system-requirements)
7. [Installation and Setup](#7-installation-and-setup)
8. [Running the Application](#8-running-the-application)
9. [Project Folder Structure](#9-project-folder-structure)
10. [Database Architecture and Schema](#10-database-architecture-and-schema)
11. [Application Architecture and Workflow](#11-application-architecture-and-workflow)
12. [API Documentation](#12-api-documentation)
13. [Application Screenshots](#13-application-screenshots)
14. [Future Enhancements](#14-future-enhancements)
15. [Contributors](#15-contributors)
16. [License](#16-license)

---

## 1. Project Overview

- **What BillBox does:** Provides a single local workspace to add, edit, delete, search, filter, and settle household bills across seven categories (`Electricity`, `Water`, `Gas`, `Broadband`, `DTH`, `Property Tax`, and `Other`), track receipts and warranties, visualize spending trends, and check upcoming deadlines on a calendar.
- **Intended users:** Individuals and families looking for a private, offline-first bill organizer configured for **Indian Rupees (`₹` INR)** by default (with optional `$`, `€`, and `£` display symbols).
- **How it works:** All bills, payment history records, and user preferences are stored locally on the device as JSON strings via `shared_preferences`. On first launch, the app seeds 9 sample Indian household bills and warranties (plus matching payment history entries for already-paid seed bills) so every screen is immediately populated.
- **Application metadata:** Package name `billbox`, Android `applicationId` / `namespace` `com.example.billbox`, version `1.0.0+1`.

---

## 2. Problem Statement

Households commonly receive recurring bills (electricity, water, gas, broadband, DTH, and property tax) along with appliance service invoices across disconnected SMS messages, emails, PDFs, and paper copies. Without a centralized tracker, families risk missing payment deadlines, forgetting warranty expiration dates, losing track of which bills are paid versus pending, or failing to notice sudden spikes in monthly utility charges.

BillBox addresses this by keeping bill schedules, payment history, receipt references, warranty countdowns, and spending summaries in one offline-first application on the user's device.

---

## 3. Project Objectives

1. Provide complete local CRUD operations for household bills without requiring registration or internet connectivity.
2. Prevent missed deadlines and duplicate payments through status tracking (`Upcoming`, `Overdue`, `Paid`), due-date reminder windows (`7`, `3`, and `1` days before due date plus overdue alerts), and duplicate-guarded payment history records.
3. Track recurring billing cycles (`One-time`, `Weekly`, `Monthly`, `Quarterly`, `Yearly`) with optional automatic scheduling of the next unpaid cycle.
4. Centralize receipt references and warranty expiration dates with exact remaining-day countdowns.
5. Deliver clear monthly, yearly, and category-wise expense breakdowns and flag unusually high bills relative to category averages.
6. Support responsive Android and Web layouts with Material 3 light, dark, and system themes.

---

## 4. Key Features and Functionalities

### Fully Implemented Features

| Feature | Implementation & User Interaction | Internal Behavior |
| :--- | :--- | :--- |
| **Dashboard (`DashboardScreen`)** | Displays a hero summary card (total pending, paid vs. total progress bar, and current-month total/paid/pending strip), KPI cards (`Overdue`, `Paid This Cycle`, `Warranty Watch`), smart reminders panel, overdue alert banner, and upcoming bills list with quick mark-paid buttons and pull-to-refresh. | Reads aggregated state from `BillController` and computed alerts from `ReminderService.buildReminders(...)`. |
| **Bill CRUD (`AddEditBillScreen`, `BillDetailScreen`)** | Create, view, edit, and delete household bills with confirmation dialogs. Validates bill name and provider length (`2–80` chars), positive finite amount (`<= ₹1,00,00,000`), and prevents due dates earlier than billing dates. Includes warranty quick presets (`+6 Months`, `+1 Year`, `+2 Years`) and receipt attachment type chips (`PDF Document`, `Image Receipt`, `Local Note`). | Persists changes immediately via `LocalBillRepository` into `shared_preferences`. Generates unique offline IDs using `IdGenerator.next(...)`. |
| **Search & Multi-Filter (`BillsListScreen`)** | Search across bill title, provider, category label, notes, and receipt reference. Filter by payment status (`All`, `Unpaid`, `Upcoming`, `Overdue`, `Paid`) and category chips (7 categories). Displays live matching bill count and subtotal, plus pull-to-refresh. | Evaluated in memory by `BillController.filterBills(...)`. |
| **Household Bill Categories** | Supports `Electricity`, `Water`, `Gas`, `Broadband`, `DTH`, `Property Tax`, and `Other`, each with a dedicated label, Material icon, and accent color. | Defined in the `BillCategory` enum (`lib/data/models/bill_category.dart`). |
| **Recurring Cycles & Payment History** | Supports `One-time`, `Weekly`, `Monthly`, `Quarterly`, and `Yearly` cycles (with month-end clamping, e.g., Jan 31 → Feb 28). Marking a bill as paid records a `PaymentRecord` and optionally prompts to schedule the next unpaid cycle. | `PaymentRecord.cycleKey` (`<billId>_YYYY-MM-DD`) prevents duplicate payment records for the same cycle. Deleting a bill preserves historical payment entries. |
| **Receipt & Warranty Vault (`VaultScreen`)** | Lists bills containing either a warranty end date or receipt reference. Searchable and filterable by warranty status (`All`, `Active`, `Expiring Soon` within 45 days, `Expired`). Shows expiry dates, exact remaining days, and attachment kind (`PDF Document`, `Image Receipt`, or `Local Reference`). | Evaluated by `BillController.filterVaultItems(...)`, `BillItem.warrantyStatus(...)`, and `AppFormatters.warrantyCountdown(...)`. |
| **Expense Insights & Anomaly Flags (`InsightsScreen`)** | Displays total tracked and pending KPIs, a 6-month bar chart, yearly summary, highest spending category card, unusually high bill alerts (configurable `+20%`, `+30%`, or `+50%` threshold above same-category peer average), paid vs. unpaid bar, category breakdown bars, upcoming recurring renewals, and recent payment history. | Computed by `AnalyticsService` (`monthlySeries`, `yearlySummary`, `highestCategory`, `detectHighBills`). |
| **Payment Calendar (`CalendarScreen`)** | Interactive monthly calendar grid accessible from the app bar and Insights screen. Color-codes overdue, upcoming, and paid deadlines with day selection to inspect bills due on a specific date, plus monthly and yearly summary cards. | Groups `BillController.bills` by `dueDate` in the visible month/year. |
| **Settings & Local Profile (`SettingsScreen`)** | Edit local household profile (`ownerName`, `householdName`), switch theme (`System`, `Light`, `Dark`), pick currency symbol (`₹ INR`, `$`, `€`, `£`), toggle smart reminder lead days (`7`, `3`, `1` days) and overdue alerts, adjust high-bill alert threshold, copy JSON backup to clipboard, reload sample bills, or clear all local data (with confirmation dialogs). | Persisted via `SettingsController` and `LocalBillRepository`. JSON export includes both bills and payment records via `BillController.exportJsonBackup()`. |
| **Error & Loading States** | Shows a `CircularProgressIndicator` during initial load, dedicated `EmptyState` placeholders across screens, and a dismissible `MaterialBanner` with `Retry` / `Dismiss` actions inside `HomeShell` when `BillController.errorMessage` is set. | Catches storage read/write exceptions inside `BillController` and surfaces messages in the shell. |
| **First-Run Sample Data** | Seeds 9 realistic Indian household bills and warranties (`BESCOM`, `JioFiber`, `Mahanagar Gas`, `BWSSB`, `Tata Play`, `BBMP Revenue`, `Daikin Care`, `Kent Service`, `V-Guard`) plus corresponding payment history for the 5 pre-paid seed bills on first launch. | Controlled by `AppSettings.hasSeededDemoData` and implemented in `seed_data.dart`. |
| **INR & Date Formatting** | Formats `₹` amounts using Indian digit grouping (e.g., `₹1,24,500`) and other currencies using standard 3-digit grouping, with tabular numerals (`FontFeature.tabularFigures()`). Formats dates and countdowns without external `intl` dependencies. | Implemented in `AppFormatters` (`lib/core/utils/formatters.dart`). |

### Partially Implemented Features

| Feature | Current State | What Is Not Yet Implemented |
| :--- | :--- | :--- |
| **Smart Due-Date Reminders** | Pure-Dart alert engine (`ReminderService`) computes `7d`, `3d`, `1d`, and overdue reminders and displays them in-app on `DashboardScreen`. | OS-level background/scheduled push notifications (no `flutter_local_notifications` or WorkManager plugin is installed, and `POST_NOTIFICATIONS` is not declared in `AndroidManifest.xml`). |
| **Bill Document Scanning (OCR)** | `BillScannerService` parses pasted OCR text (and provides 2 offline demo presets: `BESCOM` image text and `Airtel Xstream` PDF text) using regular expressions to auto-fill provider, amount, due date, category, and filename in `AddEditBillScreen` for user review. | Camera capture, gallery/file picker, on-device ML Kit OCR, and binary PDF text extraction are not integrated. |
| **Receipt Attachments** | Stores string references (`receiptRef`, e.g., `BESCOM-DEC-2026.pdf`) and optional MIME-type hints (`receiptMimeType`) in JSON. | Actual image/PDF binary storage, file browsing, and in-app document preview are not implemented. |
| **Profile Management** | Local editable display labels (`ownerName`, `householdName`) saved in `shared_preferences`. | No authentication, sign-in, password protection, multi-user isolation, or cloud sync. |

### Not Implemented

- Firebase / Supabase / REST API integration.
- Cloud backup or cross-device sync.
- Production Android release keystore signing (`android/app/build.gradle.kts` currently uses debug signing keys for release builds).

---

## 5. Technology Stack

All versions below are verified from `Source-Code/pubspec.yaml`, `Source-Code/pubspec.lock`, `Source-Code/.metadata`, and `Source-Code/android/` configuration files.

| Technology / Tool | Verified Version | Purpose |
| :--- | :--- | :--- |
| **Flutter SDK** | `3.50.4` (`stable`, rev `fd84ba6db8`, `.metadata`) | Cross-platform UI framework (Material 3) |
| **Dart SDK** | Constraint `>=3.5.0 <4.0.0` (verified local tool: `3.14.4`) | Application programming language |
| **`shared_preferences`** | `^2.3.5` (locked: `2.5.6`) | Local key-value JSON persistence |
| **`shared_preferences_android`** | `2.5.5` (transitive) | Android `SharedPreferences` implementation |
| **`shared_preferences_web`** | `2.4.3` (transitive) | Web `localStorage` implementation |
| **State Management** | Flutter built-in `ChangeNotifier` + `ListenableBuilder` | Lightweight reactive state management |
| **`flutter_lints`** | `^5.0.0` (locked: `5.0.0`, `lints: 5.1.1`) | Static analysis lint rules (`analysis_options.yaml`) |
| **`flutter_test`** / **`test_api`** | Flutter SDK / `0.7.14` | Unit and widget testing |
| **Android Gradle Plugin (AGP)** | `9.3.1` (`settings.gradle.kts`) | Android build system |
| **Kotlin Gradle Plugin** | `2.4.20` (`settings.gradle.kts`) | Android Kotlin compilation (JVM target `17`) |
| **Gradle Wrapper** | `9.5.0` (`gradle-wrapper.properties`) | Build automation wrapper |
| **Java Compatibility** | `JavaVersion.VERSION_17` | Android compile target & CI JDK (`temurin` 17) |
| **GitHub Actions** | `ubuntu-latest`, `checkout@v4`, `setup-java@v4`, `flutter-action@v2`, `upload-artifact@v4` | Automated analyze, test, release APK build, and 30-day artifact upload |

---

## 6. System Requirements

| Requirement | Details |
| :--- | :--- |
| **Operating System** | Windows, macOS, or Linux (CI builds run on `ubuntu-latest`) |
| **Flutter SDK** | Compatible with Dart `>=3.5.0 <4.0.0` (project scaffolded with Flutter `3.50.4` stable) |
| **Dart SDK** | `>=3.5.0 <4.0.0` (declared in `Source-Code/pubspec.yaml`) |
| **Java / JDK** | JDK `17` (matches `JavaVersion.VERSION_17` and `JvmTarget.JVM_17` in `android/app/build.gradle.kts`) |
| **Android SDK** | Configured dynamically by Flutter (`flutter.compileSdkVersion`, `flutter.minSdkVersion`, `flutter.targetSdkVersion`, `flutter.ndkVersion`). For Flutter `3.50.4`, defaults correspond to `compileSdk 36`, `targetSdk 36`, `minSdk 24`, and `ndkVersion 28.2.13676358` |
| **Web Preview (optional)** | Google Chrome or Microsoft Edge |
| **Recommended IDE** | VS Code (with Flutter/Dart extensions) or Android Studio |
| **Android Device / Emulator** | Any device or emulator running Android API `24` (Android 7.0) or higher |

---

## 7. Installation and Setup

### 1. Clone the repository

```powershell
git clone https://github.com/Dharanii-02/test-1.git
cd test-1
```

### 2. Navigate to the Flutter project directory

All `flutter` commands must run from `Source-Code/`:

```powershell
cd Source-Code
```

### 3. Verify your Flutter and Dart toolchain

```powershell
flutter --version
flutter doctor
```

### 4. Generate platform files (only if missing)

The Android and Web scaffolding exists locally in `Source-Code/` (`android/`, `web/`). In a fresh clone where `android/` is not tracked yet, regenerate them without overwriting `lib/` or `test/`:

```powershell
flutter create . --project-name billbox --org com.example --platforms=android,web
```

### 5. Install dependencies

```powershell
flutter pub get
```

### 6. Android device or emulator setup

- **Physical device:** Enable *Developer options* and *USB debugging*, connect via USB, and approve the RSA debugging prompt.
- **Emulator:** Create and start an AVD in Android Studio (*Device Manager*).
- Accept Android licenses if prompted:

```powershell
flutter doctor --android-licenses
```

### 7. Environment configuration

No `.env` file, API keys, Firebase config (`google-services.json` / `firebase_options.dart`), or server URLs are required. `Source-Code/android/local.properties` is machine-specific and gitignored; Flutter creates/updates it automatically when running `flutter pub get` or builds.

---

## 8. Running the Application

Run all commands from `Source-Code/`.

### Check Flutter & connected devices

```powershell
flutter --version
flutter devices
```

### Static analysis & tests

```powershell
flutter analyze
flutter test
```

> Verified test suite: **17/17 tests passing** across `test/models/bill_item_test.dart` (8), `test/services/smart_features_test.dart` (3), `test/state/bill_controller_test.dart` (4), and `test/widgets/bill_flow_test.dart` (2).  
> Note: On Flutter `3.50.4`, `flutter analyze` reports informational deprecation notices advising migration from `package:flutter/material.dart` to `package:material_ui/material_ui.dart` (introduced after `v3.47.0-0.0.pre`); the codebase intentionally retains `package:flutter/material.dart` for broader Flutter compatibility.

### Run the app

```powershell
# On a connected Android device or running emulator
flutter run

# Web preview in Chrome
flutter run -d chrome --web-port=8080
```

### Build an Android release APK

```powershell
flutter build apk --release
```

- **Generated APK output path:** `Source-Code/build/app/outputs/flutter-apk/app-release.apk`
- **Repository release copy location:** `apk/billbox-1.0.0.apk` (exists locally at ~`49.47 MB`; not tracked in Git)
- **Cloud build (GitHub Actions):** Pushing to `main` (or triggering manually via `workflow_dispatch`) runs `.github/workflows/build-apk.yml`, which generates missing platform files, runs `flutter analyze --no-fatal-infos --no-fatal-warnings`, runs `flutter test`, builds the release APK, and uploads **`billbox-1.0.0-apk`** as a downloadable 30-day artifact.
- **Signing note:** `android/app/build.gradle.kts` currently signs release builds with debug keys (`signingConfigs.getByName("debug")`). Configure a production keystore before publishing to a store.

---

## 9. Project Folder Structure

Generated/temporary directories (`.git/`, `.dart_tool/`, `build/`, `.idea/`, `android/.gradle/`) and machine-local logs are excluded below.

```text
test-HomeApplication/
├── .github/
│   └── workflows/
│       └── build-apk.yml                    # CI workflow: analyze, test, build & upload APK
├── apk/
│   ├── billbox-1.0.0.apk                    # Local release APK (untracked)
│   └── README.md                            # APK copy/install notes
├── assets/
│   ├── screenshots/
│   │   └── .gitkeep                         # Placeholder for app screenshots
│   └── README.md                            # Documentation asset notes
├── setup/                                   # Template scaffolding (not part of Flutter runtime)
│   ├── .agents/skills/commit-progression-changelog-builder/
│   │   ├── SKILL.md
│   │   └── scripts/update_changelog.py
│   ├── keylogger/Windows/                   # Optional Windows session logger scripts/source
│   ├── AGENTS.md                            # Commit workflow instructions
│   ├── COMMIT_COMMAND.md                    # /commit command template
│   └── README.md
├── Source-Code/                             # Primary Flutter application root
│   ├── android/                             # Android runner & Gradle config (Kotlin DSL)
│   │   ├── app/build.gradle.kts             # App ID, SDK targets, Java 17 & signing config
│   │   ├── app/src/main/AndroidManifest.xml # App label, launcher activity, PROCESS_TEXT query
│   │   ├── app/src/main/kotlin/com/example/billbox/MainActivity.kt
│   │   ├── gradle/wrapper/gradle-wrapper.properties
│   │   ├── gradle.properties
│   │   └── settings.gradle.kts              # AGP 9.3.1 & Kotlin 2.4.20 plugin declarations
│   ├── lib/                                 # Dart source code (31 files)
│   │   ├── main.dart                        # App entry point, persistence init & first-run seeding
│   │   ├── app.dart                         # Root MaterialApp, light/dark themes & ThemeMode
│   │   ├── core/
│   │   │   ├── services/
│   │   │   │   ├── analytics_service.dart   # Monthly series, yearly rollup & high-bill anomaly detection
│   │   │   │   ├── bill_scanner_service.dart# Pure-Dart regex OCR text parser & demo scan presets
│   │   │   │   └── reminder_service.dart    # 7d/3d/1d & overdue alert computation
│   │   │   ├── theme/
│   │   │   │   └── app_theme.dart           # Material 3 light/dark themes & BillStatusColors extension
│   │   │   └── utils/
│   │   │       ├── formatters.dart          # INR/western currency, date & warranty countdown helpers
│   │   │       └── id_generator.dart        # Monotonic timestamp-based offline ID generator
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── app_settings.dart        # Preferences, profile & reminder configuration model
│   │   │   │   ├── bill_category.dart       # BillCategory, Recurrence, BillStatus & WarrantyStatus enums
│   │   │   │   ├── bill_item.dart           # Immutable bill/receipt/warranty model + JSON codec
│   │   │   │   └── payment_record.dart      # Payment history entry model + cycleKey deduplication
│   │   │   ├── repositories/
│   │   │   │   ├── bill_repository.dart     # Abstract storage interface
│   │   │   │   ├── local_bill_repository.dart # shared_preferences JSON implementation
│   │   │   │   └── seed_data.dart           # 9 sample INR household bills & initial payment history
│   │   ├── screens/
│   │   │   ├── home_shell.dart              # Scaffold, AppBar, error banner, FAB & 4-tab NavigationBar
│   │   │   ├── dashboard_screen.dart        # Hero summary, KPI cards, smart reminders & upcoming bills
│   │   │   ├── bills_list_screen.dart       # Searchable, filterable list with live count & subtotal
│   │   │   ├── vault_screen.dart            # Searchable receipt & warranty tracker
│   │   │   ├── insights_screen.dart         # 6-month chart, anomalies, category bars & payment history
│   │   │   ├── calendar_screen.dart         # Monthly deadline calendar & yearly/monthly summaries
│   │   │   ├── add_edit_bill_screen.dart    # Validated form + OCR text auto-fill modal sheet
│   │   │   ├── bill_detail_screen.dart      # Bill details, mark paid/schedule next, edit & delete
│   │   │   └── settings_screen.dart         # Profile, theme, currency, reminders, backup & reset
│   │   ├── state/
│   │   │   ├── bill_controller.dart         # Bills & payments CRUD, filters, totals & JSON export
│   │   │   └── settings_controller.dart     # Theme, profile, currency & notification preferences
│   │   └── widgets/
│   │       ├── bill_card.dart               # Reusable bill row card with quick mark-paid button
│   │       ├── category_breakdown_bar.dart  # Horizontal proportional spend bar
│   │       ├── empty_state.dart             # Reusable empty list/filter placeholder
│   │       ├── status_badge.dart            # Paid/Upcoming/Overdue/Warranty pill badge
│   │       └── summary_metric_card.dart     # Reusable KPI metric card
│   ├── test/                                # Automated tests (4 files, 17 tests)
│   │   ├── models/bill_item_test.dart       # Model JSON, statuses, recurrence, INR & persistence tests
│   │   ├── services/smart_features_test.dart# ReminderService, BillScannerService & AnalyticsService tests
│   │   ├── state/bill_controller_test.dart  # Seed, CRUD, reopen, filtering, totals & dedup tests
│   │   └── widgets/bill_flow_test.dart      # 4-tab navigation, theme switch & add-bill form validation
│   ├── web/                                 # Web runner assets & manifest
│   ├── analysis_options.yaml                # Lint configuration (flutter_lints/flutter.yaml)
│   ├── pubspec.lock                         # Resolved dependency versions
│   ├── pubspec.yaml                         # Dependencies & SDK constraints
│   └── README.md                            # Quick-start commands for Source-Code/
├── CHANGELOG.md                             # Commit-by-commit progression history
├── IMPLEMENTATION_PLAN.md                   # Original design & milestone plan
├── PROMPT.md                                # Template build prompt
├── index.html                               # Unrelated "Hello, World!" file from initial remote merge
├── opencode.json                            # OpenCode skill/instruction wiring
└── README.md                                # This documentation file
```

---

## 10. Database Architecture and Schema

BillBox does **not** use a relational database (SQLite/Drift), Hive, or a cloud database (Firebase/Supabase). It uses **local JSON key-value persistence** via `shared_preferences` behind the abstract `BillRepository` interface so another backend can be substituted later without changing UI code.

### Storage Keys (`LocalBillRepository`)

| Key | Format | Description |
| :--- | :--- | :--- |
| `billbox_bills_v1` | JSON array of `BillItem` | All household bills, receipt references, and warranty entries |
| `billbox_payments_v1` | JSON array of `PaymentRecord` | Recorded payment history entries (newest first) |
| `billbox_settings_v1` | JSON object (`AppSettings`) | Profile labels, theme mode, currency, reminders, and demo seed flag |

Corrupted or unexpected JSON payloads safely fall back to empty lists or default `AppSettings` rather than crashing at startup.

### `BillItem` Schema (`lib/data/models/bill_item.dart`)

| Field | Dart Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `id` | `String` | Yes | Unique local identifier (`bill_<timestamp>_<seq>`) |
| `title` | `String` | Yes | Bill display name (e.g., `Home Electricity Bill`) |
| `vendor` | `String` | Yes | Provider or vendor name (e.g., `BESCOM`) |
| `amount` | `double` | Yes | Bill amount in configured currency |
| `billingDate` | `DateTime?` | No | ISO-8601 billing generation date |
| `dueDate` | `DateTime` | Yes | ISO-8601 payment deadline |
| `category` | `BillCategory` | Yes | Serialized enum name (`electricity`, `water`, `gas`, `broadband`, `dth`, `propertyTax`, `other`) |
| `recurrence` | `Recurrence` | Yes | Serialized enum name (`none`, `weekly`, `monthly`, `quarterly`, `yearly`) |
| `isPaid` | `bool` | Yes | Current payment settlement status |
| `paidAt` | `DateTime?` | No | ISO-8601 timestamp when marked paid |
| `warrantyEndDate` | `DateTime?` | No | Optional ISO-8601 warranty expiration date |
| `receiptRef` | `String?` | No | Optional local receipt filename or text note |
| `receiptMimeType` | `String?` | No | Optional MIME hint (`application/pdf`, `image/jpeg`, `text/plain`) |
| `notes` | `String` | No | Additional user notes (defaults to `""`) |
| `createdAt` | `DateTime` | Yes | Record creation timestamp |
| `updatedAt` | `DateTime` | Yes | Last modification timestamp |

### `PaymentRecord` Schema (`lib/data/models/payment_record.dart`)

| Field | Dart Type | Description |
| :--- | :--- | :--- |
| `id` | `String` | Unique payment record identifier (`pay_<timestamp>_<seq>`) |
| `billId` | `String` | Reference to the associated `BillItem.id` (preserved even if the bill is later deleted) |
| `billTitle` | `String` | Snapshot of the bill title at payment time |
| `vendor` | `String` | Snapshot of the provider name at payment time |
| `category` | `BillCategory` | Category enum at payment time |
| `amount` | `double` | Paid amount |
| `paidAt` | `DateTime` | Settlement date |
| `dueDate` | `DateTime` | Due date of the settled cycle |
| `note` | `String` | Optional note copied from the bill |
| `cycleKey` *(computed)* | `String` | `<billId>_YYYY-MM-DD`; enforces deduplication so re-toggling paid cannot duplicate history |

### `AppSettings` Schema (`lib/data/models/app_settings.dart`)

| Field | Dart Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `themeMode` | `ThemeMode` | `system` | `system`, `light`, or `dark` |
| `currencySymbol` | `String` | `'₹'` | Display currency (`₹`, `$`, `€`, `£`) |
| `reminderDaysBefore` | `int` | `3` | Legacy single lead-day setting retained in model |
| `hasSeededDemoData` | `bool` | `false` | Prevents re-seeding sample data after first launch |
| `ownerName` | `String` | `'Household Admin'` | Local profile display name |
| `householdName` | `String` | `'My Home'` | Local household label |
| `remindersEnabled` | `bool` | `true` | Master toggle for in-app smart reminders |
| `reminderDaysList` | `List<int>` | `[7, 3, 1]` | Active reminder lead windows (days before due date) |
| `overdueAlertsEnabled` | `bool` | `true` | Toggle for overdue bill reminders |
| `anomalyThresholdPercent` | `int` | `30` | Percentage above category peer average to flag high bills (`20`, `30`, `50`) |

### CRUD & Persistence Flow

- **Create (`addBill`)** — Appends `BillItem`, creates a `PaymentRecord` if saved as paid, sorts bills (unpaid first, then ascending `dueDate`), writes both JSON lists to `shared_preferences`, and notifies listeners.
- **Read (`initialize` / `reloadFromStorage`)** — Loads bills, payments, and settings on startup; seeds 9 sample bills + 5 payment records only when storage is empty and `hasSeededDemoData` is `false`.
- **Update (`updateBill` / `togglePaid`)** — Replaces the matching item by `id`, records payment history if transitioning to paid (deduplicated via `cycleKey`), optionally creates the next unpaid recurring cycle (deduplicated by title, vendor, and due date), persists, and notifies listeners.
- **Delete (`deleteBill`)** — Removes the matching `BillItem` while retaining historical `PaymentRecord` entries, then persists. (`clearAllBills()` clears both lists.)
- **Backup (`exportJsonBackup`)** — Serializes `{ app, exportedAt, billCount, paymentCount, bills, payments }` as pretty-printed JSON copied to the system clipboard.

---

## 11. Application Architecture and Workflow

BillBox follows a clean, layered offline-first architecture using Flutter's built-in `ChangeNotifier` and `ListenableBuilder`:

1. **Entry & Composition (`main.dart`, `app.dart`)** — Initializes `SharedPreferences`, constructs `LocalBillRepository`, `SettingsController`, and `BillController`, seeds demo data on first run, and mounts `BillBoxApp` with Material 3 light/dark themes (`AppTheme.light()` / `AppTheme.dark()`).
2. **UI Shell & Screens (`lib/screens/`, `lib/widgets/`)** — `HomeShell` uses an `IndexedStack` to keep state across 4 `NavigationBar` tabs (`Home`, `Bills`, `Vault`, `Insights`) and pushes modal/secondary routes (`AddEditBillScreen`, `BillDetailScreen`, `CalendarScreen`, `SettingsScreen`) via `Navigator.push`.
3. **State Layer (`lib/state/`)** — `BillController` and `SettingsController` own mutable state, business operations, filtering, totals, and error handling, broadcasting updates via `notifyListeners()`.
4. **Domain Services (`lib/core/services/`)** — Stateless pure-Dart helpers: `ReminderService` (deadline alerts), `BillScannerService` (OCR text regex parser), and `AnalyticsService` (6-month series, yearly totals, category leader, anomaly detection).
5. **Data Layer (`lib/data/`)** — Immutable models (`BillItem`, `PaymentRecord`, `AppSettings`), enums (`BillCategory`, `Recurrence`, `BillStatus`, `WarrantyStatus`), abstract `BillRepository`, concrete `LocalBillRepository`, and `seed_data.dart`.

### Architecture & Data Flow Diagram

```mermaid
flowchart TD
    UI["Screens & Widgets (HomeShell, 4 Tabs, Detail, Form, Calendar, Settings)"]
    SVC["Pure-Dart Services (ReminderService, BillScannerService, AnalyticsService)"]
    BC["BillController (ChangeNotifier)"]
    SC["SettingsController (ChangeNotifier)"]
    REPO["BillRepository (abstract interface)"]
    LOCAL["LocalBillRepository (shared_preferences JSON)"]
    PREFS[("Device Storage (billbox_bills_v1, billbox_payments_v1, billbox_settings_v1)")]

    UI -->|user actions & form input| BC
    UI -->|theme, profile & alert prefs| SC
    UI -->|compute alerts, OCR parse, charts| SVC
    BC -->|ListenableBuilder rebuilds| UI
    SC -->|ListenableBuilder rebuilds| UI
    BC --> REPO
    SC --> REPO
    REPO <|.. LOCAL
    LOCAL <--> PREFS
```

### Navigation Flow

- **Bottom `NavigationBar` (`HomeShell`):** `Home` (`DashboardScreen`) · `Bills` (`BillsListScreen`) · `Vault` (`VaultScreen`) · `Insights` (`InsightsScreen`)
- **AppBar actions:** `Payment Calendar` (`CalendarScreen`) · Quick Light/Dark toggle · `Settings` (`SettingsScreen`)
- **Contextual FAB (`Home` & `Bills` tabs):** `Add Bill` (`AddEditBillScreen`)
- **In-screen drilldowns:** Tap any bill/vault/reminder/anomaly card → `BillDetailScreen` → Edit (`AddEditBillScreen`) or Delete confirmation dialog.

---

## 12. API Documentation

**No external or internal REST/GraphQL APIs are implemented.**

BillBox operates entirely offline with no HTTP client packages, backend servers, base URLs, API endpoints, or authentication tokens. All data reads, writes, calculations, and text parsing occur locally on the device.

---

## 13. Application Screenshots

No screenshot image files currently exist in `assets/screenshots/` (only `.gitkeep` is present). Capture real app screenshots from Chrome (`flutter run -d chrome --web-port=8080`) or an Android device and save them under `assets/screenshots/` using numbered filenames, then replace the placeholders below:

| Screen | Expected Path | Status |
| :--- | :--- | :--- |
| Dashboard (`Home`) | `assets/screenshots/01-dashboard.png` | Screenshot not yet captured |
| Bills List & Filters | `assets/screenshots/02-bills-list.png` | Screenshot not yet captured |
| Add/Edit Bill & OCR Auto-Fill | `assets/screenshots/03-add-bill-ocr.png` | Screenshot not yet captured |
| Bill Details & Payment History | `assets/screenshots/04-bill-detail.png` | Screenshot not yet captured |
| Receipt & Warranty Vault | `assets/screenshots/05-vault.png` | Screenshot not yet captured |
| Expense Insights & Analytics | `assets/screenshots/06-insights.png` | Screenshot not yet captured |
| Payment Calendar | `assets/screenshots/07-calendar.png` | Screenshot not yet captured |
| Settings & Dark Theme | `assets/screenshots/08-settings-dark.png` | Screenshot not yet captured |

---

## 14. Future Enhancements

These items are **planned ideas only** and are not currently implemented:

- **Native local push notifications:** Bind `ReminderService.buildReminders(...)` to `flutter_local_notifications` and background scheduling on Android (`POST_NOTIFICATIONS` permission).
- **On-device camera & document OCR:** Connect `BillScannerService.parseExtractedText(...)` to camera/gallery capture, a PDF/file picker, and ML Kit text recognition.
- **Binary receipt storage & viewer:** Persist uploaded receipt images/PDFs locally (or optionally in encrypted cloud storage) with in-app preview.
- **JSON backup import & CSV export:** Complement the existing clipboard JSON export with file import/restore and CSV reporting.
- **Production release signing & app icons:** Replace debug signing in `android/app/build.gradle.kts` with a release keystore and add branded launcher icons.
- **Database upgrade option:** Swap `LocalBillRepository` for SQLite (e.g., `drift` or `sqflite`) behind the existing `BillRepository` interface for larger datasets and richer queries.
- **Optional cloud sync & authentication:** Only if multi-device family sharing is required in a future version.

---

## 15. Contributors

Git commit authors recorded in this repository's history (`git shortlog -sn --all`):

- `Dharanii-02` / `Dharani S` / `Dharani`
- `sanjay26k24-cloud` / `SANJAY-N0` / `SANJAY N`

*(Additional role details and formal contributor credits to be added.)*

---

## 16. License

**No license has been specified for this repository.** No `LICENSE` file was found at the project root.
