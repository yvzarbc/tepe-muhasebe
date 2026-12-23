# Tepe Muhasebe — Mobile Financial & Project Management App

**Course:** MTM4681 — Mobile Programming (Yildiz Technical University)  
**Team:** Team 28  
**Repository:** https://github.com/yvzarbc/Window-Measurement-Tracker  
**Demo Video (5 min):** `[INSERT_YOUTUBE_OR_DRIVE_VIDEO_LINK_HERE]`

---

## Overview & Scope Evolution

In **Milestone 1**, our project was proposed as **PanePlan — Glass Measure**, a focused field measurement and cost calculator for Tepe Pancur's aluminum, glass, and motorized shutter installations.

During implementation, real operational needs at Tepe Pancur showed that standalone field measurements could not remain isolated from customer balances, supplier checks, tax deadlines, and project invoicing. Consequently, the project evolved into **Tepe Muhasebe**, preserving the core dimension-to-area (`W × H cm → m²`) and quote calculation workflow while expanding into a full offline-first mobile accounting and project tracking application built with **Flutter (Android)**.

## Core Modules

1. **Overview Dashboard:** Real-time KPI cards (Bank Liquidity, Customer Receivables, Payables & Credit Cards, Pending Taxes/Checks), sync status banner, and upcoming payment alerts.
2. **Accounts (Cariler):** Manage Customers, Suppliers, Bank Accounts, and Business Credit Cards with category filtering, balance indicators, and sync status.
3. **Projects & PanePlan Measurements:** Track shutter, aluminum, and glass installations with width/height (`cm`) to area (`m²`) auto-calculation, budget vs. deposit progress bars, and status transitions (`Planned → InProgress → Completed`).
4. **Expenses & Taxes:** Track KDV (VAT), SGK premiums, supplier checks, raw materials, and workshop costs with one-tap payment status toggles.
5. **Price Quotes (Teklifler):** Generate `m²`-based quotes with automatic 20% KDV calculation and one-tap **Approve & Convert to Project** workflow.

## Architecture (MVVM + Offline-First Sync)

```text
lib/
├── main.dart                          # App bootstrap, Supabase init, MultiProvider
├── core/
│   ├── config/app_config.dart         # Environment configuration (--dart-define)
│   ├── errors/app_exception.dart      # Typed LocalDatabase, CloudSync, Validation exceptions
│   ├── theme/app_theme.dart           # Material 3 Tepe Navy & Amber design system
│   └── utils/formatters.dart          # TRY currency, date, and m² formatters
├── data/
│   ├── models/                        # AccountModel, ProjectModel, ExpenseModel, QuoteModel
│   ├── local/local_database.dart      # SQLite (sqflite) schema, seed data & offline queue
│   ├── remote/supabase_service.dart   # Supabase PostgreSQL cloud CRUD service
│   └── repositories/
│       └── accounting_repository.dart # Offline-first sync orchestrator (Local + Cloud)
├── viewmodels/
│   └── accounting_viewmodel.dart      # ChangeNotifier state, KPIs, async error handling
└── views/
    ├── home_shell.dart                # 5-tab Material 3 NavigationBar & sync trigger
    ├── dashboard/dashboard_screen.dart
    ├── accounts/accounts_screen.dart
    ├── projects/projects_screen.dart
    ├── expenses/expenses_screen.dart
    ├── quotes/quotes_screen.dart
    └── widgets/state_widgets.dart     # KpiCard, ErrorRetryView, EmptyStateView
```

## Key Dependencies (`pubspec.yaml`)

| Package | Purpose |
| --- | --- |
| `provider` | MVVM state management (`ChangeNotifier` + `MultiProvider`) |
| `sqflite` & `path` | Local SQLite relational database for offline-first persistence |
| `supabase_flutter` | Cloud PostgreSQL synchronization backend |
| `connectivity_plus` | Network detection before cloud sync attempts |
| `intl` | Turkish Lira (`₺`) currency and date formatting |
| `uuid` | Collision-free client-side UUID primary keys for offline creation |

## Setup & Installation

### 1. Prerequisites
- Flutter SDK `>= 3.24.0` (Dart `>= 3.3.0`)
- Android Studio / Android SDK (for local APK build or emulator)

### 2. Run Locally (Offline-First SQLite Mode)
```bash
git clone https://github.com/yvzarbc/Window-Measurement-Tracker.git
cd Window-Measurement-Tracker
flutter create . --platforms=android --org com.tepepancur --project-name tepe_muhasebe
flutter pub get
flutter run
```

### 3. Enable Supabase Cloud Sync (Optional)
1. Execute `supabase/schema.sql` in your Supabase project's **SQL Editor**.
2. Launch the app with your Supabase credentials:
```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

### 4. Build Android Release APK
```bash
flutter build apk --release
```
The compiled APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. Pushing to `main` also triggers `.github/workflows/build_apk.yml` to build the release APK automatically in GitHub Actions.

## Screenshots

> Add your emulator/device screenshots in `docs/screenshots/` and link them below before final upload:
- `docs/screenshots/01_dashboard.png` — Financial Overview & Sync Status
- `docs/screenshots/02_accounts.png` — Accounts (Cariler) Filterable List
- `docs/screenshots/03_projects.png` — Projects with PanePlan Dimensions & Progress
- `docs/screenshots/04_expenses.png` — Expenses, KDV/SGK Taxes & Checks
- `docs/screenshots/05_quotes.png` — Quote Calculator & Convert-to-Project Flow
