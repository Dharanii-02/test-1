# Implementation Plan — BillBox

> **Status:** Draft — awaiting approval before creating app code.  
> **Template Repo:** `test-HomeApplication` (baseline `0bc95d4` on `main`, remote `origin`)  
> **Working Folder:** `Source-Code/` (all `flutter` commands run from here)  
> **Project / Package ID (proposed):** `billbox` / `com.example.billbox`  
> **Platforms:** Android, Web (Chrome preview on port `8080`)

---

## 1. Goal

> **Note:** Only the app name **BillBox** was provided so far; the Statement and Outcome below are proposed assumptions for your confirmation.

- **Statement:** BillBox is an offline-first personal bill, receipt, and warranty organizer for everyday users and households who want to track due dates, recurring payments, purchase receipts, and warranty expirations in one private local vault—with no login and no cloud account required.
- **Outcome:** Opening BillBox displays a clean Material 3 dashboard showing overdue and upcoming bills, monthly paid vs. due totals, fast bill entry, full local CRUD for bills and receipts, a warranty tracker, spending insights, and light/dark theme support—with all data persisted locally on device.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation (`NavigationBar` — 4 destinations)

| Tab | Screen | One-Line Purpose |
| :--- | :--- | :--- |
| **Home** | `DashboardScreen` | Summary of due/overdue totals, paid progress bar, overdue alerts, upcoming bills, and quick add/mark-paid actions. |
| **Bills** | `BillsListScreen` | Searchable, filterable list of all bills (All / Upcoming / Overdue / Paid) with category chips and quick status toggles. |
| **Vault** | `VaultScreen` | Receipt and warranty archive grouped by warranty status (Active / Expiring Soon / Expired) with search and expiry countdowns. |
| **Insights** | `InsightsScreen` | Monthly paid vs. unpaid summary, category spend breakdown bars, and upcoming recurring renewal forecast. |

### Secondary / Modal Screens

| Screen | Access | One-Line Purpose |
| :--- | :--- | :--- |
| `AddEditBillScreen` | FAB / Edit button | Create or edit a bill (title, vendor, amount, due date, category, recurrence, paid toggle, notes, warranty end date, optional receipt reference). |
| `BillDetailScreen` | Tap any bill card | View full bill/receipt details, mark paid/unpaid, check warranty countdown, edit, or delete with confirmation. |
| `SettingsScreen` | App bar gear icon | Switch theme (System / Light / Dark), pick currency symbol, configure reminder lead days, copy JSON backup export, reseed sample data, or clear all data. |

---

## 3. Data Model & Local Persistence (Offline-First)

### Core Models (`lib/data/models/`)

- **`BillCategory`** (enum): `utilities`, `housing`, `subscriptions`, `groceries`, `electronics`, `health`, `transport`, `other` — each mapped to a display label, Material icon, and accent color.
- **`Recurrence`** (enum): `none`, `weekly`, `monthly`, `quarterly`, `yearly` — supports computing the next due date when marking a recurring bill paid (optional prompt/action).
- **`BillItem`** (immutable value class with `copyWith`, `toJson`, `fromJson`):
  - `id` (`String`)
  - `title` (`String`)
  - `vendor` (`String`)
  - `amount` (`double`)
  - `dueDate` (`DateTime`)
  - `category` (`BillCategory`)
  - `recurrence` (`Recurrence`)
  - `isPaid` (`bool`)
  - `paidAt` (`DateTime?`)
  - `warrantyEndDate` (`DateTime?`)
  - `receiptRef` (`String?` — local file path or note reference)
  - `notes` (`String`)
  - `createdAt` (`DateTime`)
  - `updatedAt` (`DateTime`)
- **`AppSettings`** (immutable value class with `copyWith`, `toJson`, `fromJson`):
  - `themeMode` (`ThemeMode`: `system` / `light` / `dark`)
  - `currencySymbol` (`String`, default `₹` or `$` — configurable in Settings)
  - `reminderDaysBefore` (`int`, default `3`)
  - `hasSeededDemoData` (`bool`)

### Persistence Strategy

- **Interface:** Abstract `BillRepository` defines `loadBills()`, `saveBills(List<BillItem>)`, `loadSettings()`, `saveSettings(AppSettings)`.
- **Implementation:** `LocalBillRepository` backed by `shared_preferences` (JSON-encoded strings). Works identically on **Android and Web** with no native database compilation risks.
- **State management:** Lightweight `ChangeNotifier` controllers (`BillController`, `SettingsController`) with `ListenableBuilder` / `AnimatedBuilder` — zero heavy third-party state boilerplate, easy to test.
- **Initial experience:** First run seeds realistic sample bills and warranties (`seed_data.dart`) so every tab is immediately useful; users can clear or reseed sample data in Settings.
- **Future upgrade path:** Keeping `BillRepository` abstract lets you swap to SQLite (`drift` / `sqflite`) or Hive later without changing UI code.

---

## 4. Theme & Folder Structure

### Material 3 Theme (`light` + `dark`)

- **Seed color:** Deep teal (`#0F766E`) primary with indigo (`#4F46E5`) secondary accent.
- **Semantic status colors:** Paid (green), Upcoming (amber), Overdue (crimson), Expiring Soon (orange).
- **Both modes:** `ThemeData` generated from `ColorScheme.fromSeed` for `Brightness.light` and `Brightness.dark`, `useMaterial3: true`, rounded `16px` cards, clear visual hierarchy, and tabular numerals (`FontFeature.tabularFigures()`) for currency amounts.

### Proposed `Source-Code/` Structure

```text
Source-Code/
  pubspec.yaml
  lib/
    main.dart                          # Entry point, repository init, root wiring
    app.dart                           # MaterialApp with light/dark theme & settings listener
    core/
      theme/
        app_theme.dart                 # Material 3 light & dark ThemeData + status color extension
      utils/
        formatters.dart              # Currency, relative due date, warranty countdown helpers
        id_generator.dart              # Simple offline unique ID generator
    data/
      models/
        bill_category.dart             # BillCategory & Recurrence enums with metadata
        bill_item.dart                 # BillItem immutable model + JSON serialization
        app_settings.dart              # AppSettings model + JSON serialization
      repositories/
        bill_repository.dart           # Abstract persistence contract
        local_bill_repository.dart     # shared_preferences JSON implementation
        seed_data.dart                 # Realistic offline sample bills & warranties
    state/
      bill_controller.dart             # CRUD, filtering, search, totals, category breakdown
      settings_controller.dart         # ThemeMode, currency, reminder days, backup/reset
    screens/
      home_shell.dart                  # Scaffold + NavigationBar (4 tabs) + FAB
      dashboard_screen.dart            # Home overview tab
      bills_list_screen.dart           # Searchable & filterable bills tab
      vault_screen.dart                # Receipts & warranty tracker tab
      insights_screen.dart             # Monthly spend & category breakdown tab
      add_edit_bill_screen.dart        # Create/edit bill modal form
      bill_detail_screen.dart          # Full bill details, status toggle, edit/delete
      settings_screen.dart             # Theme, currency, JSON backup copy, data management
    widgets/
      bill_card.dart                   # Reusable bill row card with status pill & quick action
      summary_metric_card.dart         # Dashboard KPI card
      status_badge.dart                # Paid / Upcoming / Overdue / Warranty badge
      empty_state.dart                 # Clean placeholder widget for empty lists/filters
      category_breakdown_bar.dart      # Horizontal proportional bar for Insights
  test/
    models/
      bill_item_test.dart              # Serialization, overdue/warranty helpers, recurrence logic
    state/
      bill_controller_test.dart        # CRUD, filtering, search, totals, category aggregation
    widgets/
      bill_flow_test.dart              # Navigation shell, add bill, mark paid, theme switch
```

---

## 5. Milestones (M1 – M6) & Screenshot Map

Each milestone is one small, working, commit-ready increment.

| Milestone | Delivers | Screenshot |
| :--- | :--- | :--- |
| **M1 — Shell & Theme** | `MaterialApp` with Material 3 light/dark theme, 4-tab `NavigationBar` (`home_shell.dart`), placeholder/empty states for all 4 tabs, and working `SettingsScreen` theme toggle. | `assets/screenshots/01-shell-theme.png` |
| **M2 — Data Layer & Seed** | `BillItem`, `BillCategory`, `Recurrence`, `AppSettings`, `BillRepository`, `LocalBillRepository` (`shared_preferences`), `seed_data.dart`, `BillController`, `SettingsController`, and unit tests. | `assets/screenshots/02-dashboard-seeded.png` |
| **M3 — Dashboard** | Complete `DashboardScreen`: monthly paid/due KPI cards, paid progress indicator, overdue alert banner, upcoming bills section, quick mark-paid toggle, and quick-add FAB. | `assets/screenshots/03-dashboard-actions.png` |
| **M4 — Bills CRUD & Detail** | `BillsListScreen` (search bar, status chips, category chips), `AddEditBillScreen` (validated form with date pickers, recurrence & optional warranty/receipt ref), and `BillDetailScreen` (edit, delete confirm, mark paid with next-cycle option for recurring bills). | `assets/screenshots/04-bills-and-form.png` |
| **M5 — Receipt & Warranty Vault** | `VaultScreen`: lists items with warranty dates or receipt references, status filter chips (Active / Expiring Soon / Expired / All), expiry countdown badges, search, and detail navigation. | `assets/screenshots/05-vault-warranties.png` |
| **M6 — Insights & Polish** | `InsightsScreen` (monthly spend totals, paid vs. unpaid summary, category breakdown bars, upcoming renewals), `SettingsScreen` polish (currency symbol, JSON backup copy, clear/reseed data), final widget tests, and dark-mode verification. | `assets/screenshots/06-insights-dark.png` |

---

## 6. Verification Per Milestone

For every milestone **M1 – M6**:

1. Run `flutter analyze` inside `Source-Code/` → target **0 errors** (and clean lints).
2. Run `flutter test` inside `Source-Code/` → all unit and widget tests pass; paste real output.
3. Run `flutter run -d chrome --web-port=8080`, maximize Chrome, and save screenshot to `assets/screenshots/NN-short-name.png` (if capture fails or Flutter is unavailable, record `"screenshot not captured"` — never fabricate one).
4. List changed files and ask: `Commit these files?` with a suggested commit message.
5. After approval, run the two-commit workflow via `commit-progression-changelog-builder`: primary commit + `docs(changelog): record progression for <hash>` referencing the screenshot, then push to `origin`.

---

## 7. Step 5 Release Targets (When Environment Is Ready)

- `flutter build apk --release` → copy to `apk/billbox-1.0.0.apk` (do not commit binary unless requested)
- `flutter build appbundle --release` → copy to `apk/billbox-1.0.0.aab` (do not commit binary unless requested)
- Run `setup\keylogger\Windows\check.ps1` and report status honestly (built / running / logging).

---

## 8. Risks & Open Questions

1. **Missing local tools (from Step 1 audit):**
   - `flutter` is not installed / not in `PATH` — Step 3 (`flutter create`), Step 4 (`analyze`, `test`, `run`), and Step 5 (`build apk`/`appbundle`) cannot run in this environment until Flutter SDK is installed (and Android SDK / `adb` for Android builds).
   - `python` / `py` is not working (only WindowsApps alias stubs) — `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py` cannot run directly until Python is installed, though `CHANGELOG.md` can still be updated manually per `SKILL.md` format.
   - `opencode` CLI is not installed / not in `PATH` (`opencode.json` is properly configured in the repo).
2. **Confirm Statement & Outcome for BillBox:** Does the assumed scope (bills + receipts + warranties + spending insights, offline-first, no login) match what you want? Let me know if you also want camera/file-picker receipt image attachments, local push notifications, or CSV export.
3. **Confirm package ID & default currency:** Defaulting to `com.example.billbox` and configurable currency (`₹` / `$` / `€` / `£`).
4. **Commit count:** `PROMPT.md` targets ~20 commits (10 checkpoints × 2 commits). Because Step 1 required no baseline commit (`0bc95d4` was already clean), the remaining workflow naturally produces ~18 commits (Step 2, Step 3, M1–M6, Step 5), or 20+ if any larger milestone (e.g., M4) is split into two clean commits.
5. **Outer repository boundary:** All files and commits stay strictly inside `test-HomeApplication/`. Nothing in `c:\sample-test\` will be modified or committed.
