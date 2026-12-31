import 'package:dharma_daily/data/deity_backdrops.dart';
import 'package:dharma_daily/data/prefs_service.dart';
import 'package:dharma_daily/theme.dart';
import 'package:dharma_daily/widgets/backdrop_picker_sheet.dart';
import 'package:dharma_daily/widgets/glass_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  group('Frost Glass UI Component Tests', () {
    testWidgets('GlassCard and CelestialBackdrop render cleanly in dark mode',
        (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: CelestialBackdrop(
            animate: false,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: GlassCard(
                  onTap: () => tapped = true,
                  child: const Text('Sacred Glass'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Sacred Glass'), findsOneWidget);
      await tester.tap(find.text('Sacred Glass'));
      expect(tapped, isTrue);
    });

    testWidgets('FloatingGlassNavDock switches active index on tap',
        (WidgetTester tester) async {
      int selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            bottomNavigationBar: FloatingGlassNavDock(
              currentIndex: selected,
              onTap: (i) => selected = i,
              items: const [
                GlassNavItem(icon: Icons.wb_sunny_outlined, label: 'Today'),
                GlassNavItem(icon: Icons.calendar_month, label: 'Panchang'),
                GlassNavItem(icon: Icons.auto_stories, label: 'Library'),
                GlassNavItem(icon: Icons.spa, label: 'Sadhana'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Sadhana'), findsOneWidget);
      await tester.tap(find.text('Sadhana'));
      expect(selected, 3);
    });

    testWidgets('GlassDialog and liquidTabIndicator build cleanly',
        (WidgetTester tester) async {
      final indicator = liquidTabIndicator(GlassPalette.dark);
      expect(indicator.borderRadius, BorderRadius.circular(999));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: CelestialBackdrop(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: GlassDialog(
                title: const Text('Liquid Prompt'),
                content: const Text('Refractive glass modal'),
                actions: [
                  TextButton(
                    onPressed: () {},
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Liquid Prompt'), findsOneWidget);
      expect(find.text('Refractive glass modal'), findsOneWidget);
    });

    testWidgets('SacredBackdrops & DeityBackdropStrip update backdrop live',
        (WidgetTester tester) async {
      expect(SacredBackdrops.deityPhotos.length, 6);
      expect(
        SacredBackdrops.resolve('daily', now: DateTime(2026, 12, 28)).id,
        'shiva',
      );
      expect(SacredBackdrops.resolve('krishna').assetPath,
          'assets/images/bg_krishna.jpg');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: CelestialBackdrop(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Column(
                children: [
                  Builder(
                    builder: (ctx) => ElevatedButton(
                      onPressed: () => showBackdropPickerSheet(ctx),
                      child: const Text('Pick Deity'),
                    ),
                  ),
                  ValueListenableBuilder<String>(
                    valueListenable: PrefsService.backdropNotifier,
                    builder: (_, id, __) => DeityBackdropStrip(
                      activeId: id,
                      onSelected: (next) =>
                          PrefsService.setSelectedBackdropId(next),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      tester.view.physicalSize = const Size(400, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.tap(find.text('Krishna'));
      await tester.pump();
      expect(PrefsService.selectedBackdropId, 'krishna');

      await PrefsService.setSelectedBackdropId('daily');
      await tester.tap(find.text('Pick Deity'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Sacred Deity Backdrop'), findsOneWidget);

      // Verify Daily Darshan Active badge and Auto Vara badge never overlap
      final activeRect = tester.getRect(
        find.ancestor(
          of: find.text('Active'),
          matching: find.byType(GlassPill),
        ),
      );
      final autoRect = tester.getRect(
        find.ancestor(
          of: find.text('Auto Vara'),
          matching: find.byType(GlassPill),
        ),
      );
      expect(activeRect.overlaps(autoRect), isFalse);

      // Verify GlassPill maintains natural compact height & horizontal alignment in ListView
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  GlassPill(label: 'Deity Photo', onTap: () {}),
                  const SizedBox(width: 8),
                  GlassPill(label: 'Leaderboard', onTap: () {}),
                  const SizedBox(width: 8),
                  GlassPill(label: 'Day Timeline', onTap: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      final deityRect =
          tester.getRect(find.widgetWithText(GlassPill, 'Deity Photo'));
      final boardRect =
          tester.getRect(find.widgetWithText(GlassPill, 'Leaderboard'));
      final timelineRect =
          tester.getRect(find.widgetWithText(GlassPill, 'Day Timeline'));
      expect(deityRect.center.dy, closeTo(boardRect.center.dy, 0.5));
      expect(boardRect.center.dy, closeTo(timelineRect.center.dy, 0.5));
      expect(boardRect.height, lessThan(40));
    });
  });
}
