# Zero-Flicker Frost Glass & Multi-Screen Experience Plan

**Goal:** Eliminate GPU/BackdropFilter scrolling color flicker and expand Dharma Daily into a rich multi-screen journey modeled on the 54-screen reference flow (Onboarding, Daily Timeline, Custom Month Grid Calendar, Full-Screen Scripture/Stotra Readers, Saved Bookmarks, Profile/Avatar Customizer, Share Wisdom Card, Updates).

## Root Cause of Flickering
1. `CelestialBackdrop` animated `CustomPainter` every frame around the entire `Scaffold` + `IndexedStack`, forcing continuous invalidation behind nested `BackdropFilter` layers.
2. Putting `BackdropFilter` inside scrollable `ListView` / `SingleChildScrollView` cards triggers Android GPU `saveLayer` tile flickering during scroll.

## Fix
- Isolate `CelestialBackdrop` into a static `RepaintBoundary` (`shouldRepaint => false`).
- Set `GlassCard(useBlur: false)` by default for scrollable cards using crisp multi-stop translucent glass gradients + specular top highlight + hairline border, keeping real `BackdropFilter` (`useBlur: true`) only on stationary chrome (`FloatingGlassNavDock`, modal sheets) inside `RepaintBoundary`.

## New Screens & Flows
1. `lib/screens/onboarding_screen.dart` (4-step setup: Welcome, Interests, Profile & Avatar, Verse Pulse Cadence)
2. `lib/screens/timeline_screen.dart` (Chronological day Muhurta & Choghadiya timeline)
3. `lib/screens/calendar_screen.dart` (Custom month calendar grid with festival/Ekadashi/Purnima markers)
4. `lib/screens/scripture_reader_screen.dart` & `lib/screens/stotra_reader_screen.dart` (Full-screen immersive readers + chant focus timer)
5. `lib/screens/bookmarks_screen.dart` (Saved shlokas & favorite rituals manager + filter + export)
6. `lib/screens/profile_screen.dart`, `lib/screens/share_wisdom_screen.dart`, `lib/screens/updates_screen.dart`
