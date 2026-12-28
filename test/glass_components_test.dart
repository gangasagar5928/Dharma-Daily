import 'package:dharma_daily/theme.dart';
import 'package:dharma_daily/widgets/glass_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
  });
}
