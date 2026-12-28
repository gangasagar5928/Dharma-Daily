# Dharma Daily Frost Glass Rebuild & Engagement Hooks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix failing GitHub Actions CI/CD, rebuild Dharma Daily from scratch with a bespoke Frost Glass UI system, expand offline Panchang/Vedic/Stotra/Festival/Tradition content, and add sticky 5–6 hour Verse Time notifications + daily Sadhana retention hooks.

**Architecture:** Preserve all existing domain helpers (`ChoghadiyaCalculator`, `RahuKaalHelper`, `NakshatraPada`, `DevanagariSearch`, `EkadashiParanaWindow`, `AbhijitMuhurtaCalculator`, `BrahmaMuhurtaCalculator`, `RegionalFestivalFilter`, `BookmarkExportService`) and JSON schemas while adding an astronomical fallback engine (`PanchangEngine`), rich Stotra/Veda/Tradition/Festival datasets, local scheduled notification + streak/Mala engagement services (`NotificationService`, `SadhanaService`), and a unified Frost Glass UI design system (`CelestialBackdrop`, `GlassCard`, `FloatingGlassNavDock`) across 4 screens (`Today`, `Panchang`, `Library`, `Sadhana`).

**Tech Stack:** Flutter 3.44.5+ / Dart 3, `google_fonts`, `shared_preferences`, `intl`, `flutter_pdfview`, `path_provider`, `url_launcher`, `http`, `flutter_local_notifications`, `timezone`.

## Global Constraints
- CI/CD must pass cleanly on both local Flutter `3.44.5` and GitHub Actions `ubuntu-latest` (`dart format --output=none --set-exit-if-changed lib/ test/`, `flutter analyze`, `flutter test`, `flutter build apk --release --target-platform android-arm64 --android-skip-build-dependency-validation`).
- All unit and widget tests must remain 100% offline-safe (`dart:io` for JSON tests, no unguarded network calls, graceful no-op fallback in `NotificationService` when running inside headless unit/widget test bindings).
- Preserve existing public signatures on `DataService`, `PrefsService`, and all `lib/models/*.dart` helpers so existing tests continue passing alongside new tests.
- All code must be formatted with `dart format` and have 0 warnings/errors in `flutter analyze`.

## Review Focus
1. **CI Analyzer Drift Across Flutter Versions**: Flutter `3.50.4` deprecates `package:flutter/material.dart` (`deprecated_member_use` info), breaking `flutter analyze` unless CI Flutter version is pinned or analyzer rules handle cross-version info cleanly.
2. **Dates Outside `panchang_2026.json` (`2026-01-01`..`2027-03-31`)**: Viewing dates in 2027–2030 must seamlessly compute accurate Tithi, Nakshatra + Pada, Paksha, Yoga, Karana, Hindu Masa, Rahu Kaal, Abhijit Muhurta, Brahma Muhurta, and Choghadiya via `PanchangEngine` instead of showing an empty "requires upcoming data pack" card.
3. **Notification Plugin in Widget/Unit Tests & Offline Android**: Scheduling 5–6 hour Verse Time reminders must never crash in `flutter test` (where platform channels do not exist) and must enable Android `coreLibraryDesugaring` (`desugar_jdk_libs:2.1.4`) + `POST_NOTIFICATIONS` / boot receiver permissions.
4. **Devanagari Search & Empty State Resilience**: Searching Sanskrit with or without matras/accents/spaces across Scriptures, Vedas, Purans, Stotras, and Traditions must return results gracefully without throwing on empty lists.
5. **Streak Rollover & Midnight Boundary**: `SadhanaService` must increment streak once per calendar day, preserve streak on same-day repeat actions, reset cleanly if >1 day missed, and persist Japa Mala progress across restarts.

---

### Task 1: Fix CI/CD Pipeline, Analysis Options & Android Notification Build Config

**Files:**
- Create: `analysis_options.yaml`
- Modify: `.github/workflows/ci.yml`
- Modify: `pubspec.yaml`
- Modify: `android/app/build.gradle`
- Modify: `android/app/src/main/AndroidManifest.xml`

**Interfaces:**
- Produces: Stable CI workflow pinning compatible Flutter/analyzer rules and Android `coreLibraryDesugaring` support for `flutter_local_notifications` + `timezone`.

- [ ] **Step 1: Add `analysis_options.yaml`**
  Configure `package:flutter_lints/flutter.yaml` with `analyzer: errors: deprecated_member_use: ignore` (to prevent cross-SDK `flutter/material.dart` info-level churn from breaking strict CI while still catching all warnings/errors/unused symbols).
- [ ] **Step 2: Update `.github/workflows/ci.yml`**
  Pin `flutter-version: '3.44.5'` (or retain `channel: 'stable'` with `flutter analyze --no-fatal-infos` — use `flutter analyze --no-fatal-infos` + `flutter-version: '3.44.5'`? Keep `channel: 'stable'` with `--no-fatal-infos` OR pin `3.44.5` so APK build + analyzer match local SDK deterministically; use `flutter-version: '3.44.5'` and `--no-fatal-infos` on analyze).
- [ ] **Step 3: Add `flutter_local_notifications` and `timezone` to `pubspec.yaml`**
  Run `flutter pub get` to verify resolution with `flutter_pdfview`, `google_fonts`, `shared_preferences`.
- [ ] **Step 4: Enable `coreLibraryDesugaringEnabled true` & Java 17 in `android/app/build.gradle` + permissions/receivers in `AndroidManifest.xml`**
  Add `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`, and `ScheduledNotificationReceiver` + `ScheduledNotificationBootReceiver`.
- [ ] **Step 5: Verify `flutter analyze` and `flutter test` pass before feature work**
- [ ] **Step 6: Commit Task 1**

---

### Task 2: Expand Rich Content Datasets (Vedas, Stotras/Aartis, Festivals, Traditions, Japa Mantras)

**Files:**
- Modify: `assets/data/vedas_full.json`
- Create: `assets/data/stotras_aartis.json`
- Create: `assets/data/mantras_japa.json`
- Modify: `assets/data/festivals.json`
- Modify: `assets/data/traditions.json`
- Test: `test/content_richness_test.dart`

**Interfaces:**
- Produces: Enriched `vedas_full.json` (each Veda has non-empty `sample_suktas`), `stotras_aartis.json` (>= 8 full devotional Stotras/Aartis/Mantras with Sanskrit, transliteration, translation, meaning), `mantras_japa.json` (>= 8 Japa mantras), `festivals.json` (covering through 2028), `traditions.json` (>= 16 entries).

- [ ] **Step 1: Write failing `test/content_richness_test.dart`**
  Assert: each of 4 Vedas in `vedas_full.json` has `sample_suktas.isNotEmpty`; `stotras_aartis.json` parses >= 8 items with `sanskrit`, `transliteration`, `translation`; `mantras_japa.json` parses >= 8 mantras; `festivals.json` includes 2027 & 2028 dates; `traditions.json` has >= 16 items.
- [ ] **Step 2: Run test to verify failure**
  Run: `flutter test test/content_richness_test.dart` -> Expected FAIL.
- [ ] **Step 3: Populate `vedas_full.json`, `stotras_aartis.json`, `mantras_japa.json`, `festivals.json`, `traditions.json`**
- [ ] **Step 4: Run `flutter test test/content_richness_test.dart test/data_test.dart test/id_mapping_test.dart`**
  Expected PASS.
- [ ] **Step 5: Commit Task 2**

---

### Task 3: Offline Continuous Panchang Ephemeris Engine & Model Upgrades

**Files:**
- Create: `lib/models/panchang_engine.dart`
- Modify: `lib/models/models.dart`
- Modify: `lib/data/data_service.dart`
- Test: `test/panchang_engine_test.dart`

**Interfaces:**
- Produces:
  - `PanchangEngine.computeForDate(DateTime date, {String region = 'North India'}) -> PanchangDay`
  - `StotraText` (`id`, `title`, `titleHi`, `category`, `deity`, `benefit`, `verses: List<Verse>`)
  - `JapaMantra` (`id`, `title`, `sanskrit`, `transliteration`, `meaning`, `deity`, `recommendedCount`)
  - `DataService.getPanchangOrCompute(DateTime date, {String region})` returning JSON row when available or `PanchangEngine.computeForDate` seamlessly, plus `stotras`, `japaMantras`, `searchAllVerses(String query)` using `DevanagariSearch`.

- [ ] **Step 1: Write failing `test/panchang_engine_test.dart`**
  Assert: `PanchangEngine.computeForDate(DateTime(2027, 8, 15))` returns valid `PanchangDay` with non-empty `tithi`, `paksha`, `nakshatra`, `yoga`, `karan`, `rahuKaal`, `abhijitMuhurta`, `hinduMonth`, `sunLon` in `[0,360)`, `moonLon` in `[0,360)`; `computeForDate(DateTime(2026, 3, 25))` aligns within +/- 1 tithi of `panchang_2026.json`; `SunriseSunsetCalculator.estimate(date)` returns sunrise before sunset.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `PanchangEngine`, `StotraText`, `JapaMantra`, and update `DataService`**
- [ ] **Step 4: Run `flutter test test/panchang_engine_test.dart test/panchang_test.dart`** -> Expected PASS.
- [ ] **Step 5: Commit Task 3**

---

### Task 4: Engagement Hooks — `SadhanaService` (Streaks, Punya XP, Japa Mala, Pulse Countdown) & `NotificationService` (5–6h Verse Time Alerts)

**Files:**
- Modify: `lib/data/prefs_service.dart`
- Create: `lib/services/sadhana_service.dart`
- Create: `lib/services/notification_service.dart`
- Test: `test/sadhana_service_test.dart`
- Test: `test/notification_schedule_test.dart`

**Interfaces:**
- Produces:
  - `PrefsService`: streak (`streakCount`, `lastActiveDate`, `punyaPoints`, `totalMalas`, `currentMalaBeads`, `selectedMantraId`, `versePulseIntervalHours` default `6`, `sadhanaChecklistDate`, `sadhanaTasksDone`, `lastVerseDrawIndex`, `nextVersePulseEpochMs`, `eveningReminderAlert`).
  - `SadhanaService`: `recordActivity(String activityKey, {DateTime? now})`, `incrementMalaBead({DateTime? now})`, `resetCurrentMala()`, `getStreakCount({DateTime? now})`, `getNextVersePulseRemaining({DateTime? now})`, `getVerseOfPulse({required List<Verse> pool, DateTime? now})`, `getCurrentMilestoneBadge()`.
  - `NotificationService`: `init({bool testMode = false})`, `scheduleAllRecurringHooks({required int intervalHours, required bool versePulseEnabled, required bool panchangEnabled, required bool eveningSadhanaEnabled, required bool festivalEnabled, List<Verse>? versePool, PanchangDay? todayPanchang})`, `buildNextVerseNotificationPayload(...)`, `sendInstantTestVersePulse(...)`, `cancelAll()`.

- [ ] **Step 1: Write failing tests `test/sadhana_service_test.dart` and `test/notification_schedule_test.dart`**
  Test streak increment across consecutive days, same-day idempotency, gap reset, 108-bead rollover incrementing `totalMalas` and awarding Punya XP, 5–6h pulse countdown math, and quiet-hours-safe notification slot generation (between 06:00 and 22:00 at 5h/6h cadence).
- [ ] **Step 2: Run tests to verify failure**
- [ ] **Step 3: Implement `PrefsService` additions, `SadhanaService`, and `NotificationService`**
- [ ] **Step 4: Run `flutter test test/sadhana_service_test.dart test/notification_schedule_test.dart`** -> Expected PASS.
- [ ] **Step 5: Commit Task 4**

---

### Task 5: Frost Glass Design System & Reusable Components

**Files:**
- Modify: `lib/theme.dart`
- Create: `lib/widgets/glass_components.dart`
- Modify: `lib/widgets/widgets.dart`
- Test: `test/glass_components_test.dart`

**Interfaces:**
- Produces:
  - `AppTheme.darkTheme`, `AppTheme.lightTheme`, `AppTheme.glassPalette(BuildContext)` (colors for indigo-obsidian dark aurora vs alabaster-dawn light aurora, saffron glow, gold rim, crimson Rahu alert, emerald Shubha pill).
  - `CelestialBackdrop({required Widget child})`
  - `GlassCard({required Widget child, EdgeInsetsGeometry? padding, EdgeInsetsGeometry? margin, double borderRadius = 22, double blurSigma = 18, Color? tintColor, Color? borderColor, VoidCallback? onTap})`
  - `GlassPill({required String label, IconData? icon, Color? accentColor, VoidCallback? onTap})`
  - `FloatingGlassNavDock({required int currentIndex, required ValueChanged<int> onTap, required List<GlassNavItem> items})`
  - Rebuilt `SectionHeader`, `CelestialPanchangHero`, `DailyVerseGlassCard`, `FestivalGlassCard`, `TraditionGlassCard`.

- [ ] **Step 1: Write failing `test/glass_components_test.dart`**
  Verify `CelestialBackdrop`, `GlassCard`, `GlassPill`, `FloatingGlassNavDock` render in both dark and light `AppTheme` and handle taps cleanly.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `lib/theme.dart`, `lib/widgets/glass_components.dart`, and `lib/widgets/widgets.dart`**
- [ ] **Step 4: Run `flutter test test/glass_components_test.dart`** -> Expected PASS.
- [ ] **Step 5: Commit Task 5**

---

### Task 6: Rebuild Core Screens (`Today` Home, `Panchang`, `Library`, `Sadhana`, `DetailSheets`, `DrivePdfScreen`, `MainNavigationScreen`)

**Files:**
- Modify: `lib/main.dart`
- Modify: `lib/screens/home_screen.dart`
- Modify: `lib/screens/calendar_screen.dart`
- Modify: `lib/screens/library_screen.dart`
- Create: `lib/screens/sadhana_screen.dart`
- Modify: `lib/screens/detail_sheets.dart`
- Modify: `lib/screens/drive_pdf_screen.dart`
- Test: `test/widget_test.dart`

**Interfaces:**
- Consumes: `DataService`, `PrefsService`, `SadhanaService`, `NotificationService`, `PanchangEngine`, `ChoghadiyaCalculator`, `RahuKaalHelper`, `NakshatraPada`, `AbhijitMuhurtaCalculator`, `BrahmaMuhurtaCalculator`, `DevanagariSearch`, `RegionalFestivalFilter`, `BookmarkExportService`, `GlassCard`, `CelestialBackdrop`, `FloatingGlassNavDock`.
- Produces: Complete 4-tab Frost Glass application with live Verse Time 5–6h hook card, Choghadiya + Muhurta timeline, 5-tab enriched Library (Scriptures, 4 Vedas w/ Suktas, 18 Purans, Stotras & Aartis, 16 Traditions w/ regional filters), Interactive 108-bead Japa Mala, Streak & Notification Hub, and frosted reader sheets with font-size & Devanagari search.

- [ ] **Step 1: Rebuild `lib/screens/detail_sheets.dart` and `lib/screens/drive_pdf_screen.dart` with Frost Glass styling, verse search, font zoom, Stotra reader sheet, and upgraded Notification settings sheet (4h/5h/6h/8h Verse Pulse cadence + test pulse trigger)**
- [ ] **Step 2: Rebuild `lib/screens/home_screen.dart` (`Today` Dashboard with Celestial Panchang Hero, active Choghadiya/Rahu Kaal pill, 5–6h Verse Pulse Hook + Draw Next Verse, Daily Sadhana 3-orb checklist, Upcoming Festivals rail, Featured Tradition)**
- [ ] **Step 3: Rebuild `lib/screens/calendar_screen.dart` (Continuous Panchang via JSON + `PanchangEngine`, 8-slot Choghadiya timeline, Brahma/Abhijit/Rahu Kaal cards, Nakshatra Pada, Ekadashi Parana note, region selector)**
- [ ] **Step 4: Rebuild `lib/screens/library_screen.dart` (5 frosted sub-tabs: Scriptures + Continue Reading hero, 4 Vedas w/ Suktas, 18 Purans, Stotras & Aartis, Traditions w/ regional filter pills + `DevanagariSearch` + bookmark JSON export)**
- [ ] **Step 5: Create `lib/screens/sadhana_screen.dart` (Interactive 108-bead Japa Mala dial, Streak & Punya milestone badges, Verse Pulse schedule controls, Bookmarks manager, Theme & Region controls)**
- [ ] **Step 6: Rebuild `lib/main.dart` (Frost Glass splash, 4-tab `FloatingGlassNavDock`, frosted `Drawer`, `NotificationService` bootstrap)**
- [ ] **Step 7: Expand `test/widget_test.dart` to test `AppTheme` + `SadhanaScreen` / `HomeScreen` / `MainNavigationScreen` rendering**
- [ ] **Step 8: Format, analyze, and run entire test suite**
  Run: `dart format lib/ test/ ; flutter analyze --no-fatal-infos ; flutter test`
- [ ] **Step 9: Commit Task 6**

---

### Task 7: Final Full Verification & Push to GitHub

**Files:**
- Verify all modified/created files, `git status`, `dart format --output=none --set-exit-if-changed lib/ test/`, `flutter analyze`, `flutter test`, and monitor GitHub Actions run.

- [ ] **Step 1: Run `dart format --output=none --set-exit-if-changed lib/ test/`** -> Exit 0.
- [ ] **Step 2: Run `flutter analyze`** -> 0 issues locally.
- [ ] **Step 3: Run `flutter test`** -> All tests pass.
- [ ] **Step 4: Push to `origin main` and verify GitHub Actions `Dharma Daily CI` succeeds (including APK build!).**
