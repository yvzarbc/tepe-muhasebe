# Tepe Pancur (Tepe Muhasebe) — Flutter Android App

**Course:** MTM4681 — Mobile Programming (Yildiz Technical University)  
**Team:** Team 28 — Ebubekir Yavuz Arabacı (21051061)  
**Repository:** https://github.com/yvzarbc/tepe-muhasebe  
**Production Web/PWA Counterpart:** https://tepe-pancur.vercel.app  
**Demo Video (Live Android APK Walkthrough):** https://drive.google.com/file/d/1Pm9Qo9NxrUc1BCn4xFNapkSENosqKekF/view?usp=sharing (also included directly in `demo/Team28_TepeMuhasebe_Demo.mp4`, 1.6 MB)

---

## Overview & Scope Evolution

In **Milestone 1**, Team 28 proposed **PanePlan — Glass Measure**, a field measurement and cost calculator for Tepe Pancur's aluminum, glass, and motorized shutter jobs. Based on real workshop operations, we first built a web PWA (`https://tepe-pancur.vercel.app`) and then ported its complete design system (`#0F172A` Slate Dark, `#2563EB` Primary Blue, Light/Dark Mode) and all **11 accounting & project modules** into a native offline-first **Flutter Android** application for MTM4681.

## All 11 Ported Modules (Matching `tepe-pancur.vercel.app`)

**5-Tab Mobile Bottom Navigation:** `Ana Sayfa`, `Cariler`, `Teklifler`, `Giderler`, `Projeler`  
**Full 11-Module Dark Slate Drawer Sidebar:**
1. **Ana Sayfa (Dashboard):** Kasa & Banka, Toplam Alacak, Toplam Borç, Bekleyen Gider/Vergi KPIs and upcoming due-date alerts.
2. **Cariler:** Customers (`Musteri`) and Suppliers (`Tedarikci`) with color-coded balances.
3. **Projeler:** Preserves Milestone 1 PanePlan `W × H (cm) → m²` calculation, budget vs. deposit progress bars, and lifecycle status.
4. **Teklifler:** Automated `m² × unit price + 20% KDV` quote engine with one-tap **Onayla & Projeye Dönüştür**.
5. **Ana Kasa & Bankalar:** Bank accounts and business credit cards liquidity tracking.
6. **Çekler:** Supplier check maturity tracking.
7. **Şirket Giderleri:** Workshop rent, utilities, and operating expenses.
8. **Vergiler:** KDV (VAT) and SGK premium declarations with one-tap paid toggles.
9. **Araç Giderleri:** Service vehicle fuel and maintenance tracking.
10. **Özet Rapor:** Net financial position summary report.
11. **Yedekleme & Ayarlar:** Dark/Light theme toggle (`#0F172A`) and **Tek Tıkla JSON Yedek Al** (one-click SQLite JSON export).

## Architecture (MVVM + Provider + Offline-First SQLite + Supabase `om_records`)

- **State Management:** `AccountingViewModel` (`ChangeNotifier` + `MultiProvider`), concurrent `Future.wait` loading, reactive Dark/Light `ThemeMode`.
- **Local Persistence:** SQLite (`sqflite`) offline-first database (`tepe_pancur_v2.db`) with `is_synced` queue.
- **Cloud Sync (Optional):** `SupabaseService` targeting Tepe Pancur's `om_records` table when `--dart-define=SUPABASE_URL=...` and `--dart-define=SUPABASE_ANON_KEY=...` are provided.
- **Automated APK Build:** `.github/workflows/build_apk.yml` compiles `app-release.apk` automatically on every push to `main`.

## Setup & Run

```bash
git clone https://github.com/yvzarbc/tepe-muhasebe.git
cd tepe-muhasebe
flutter create . --platforms=android --org com.tepepancur --project-name tepe_muhasebe
flutter pub get
flutter test
flutter run
flutter build apk --release
```
