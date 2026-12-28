import 'package:dharma_daily/data/prefs_service.dart';
import 'package:dharma_daily/screens/sadhana_screen.dart';
import 'package:dharma_daily/theme.dart';
import 'package:dharma_daily/widgets/glass_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  testWidgets(
      'Frost Glass app shell and Sadhana 108 Mala render and tap cleanly',
      (WidgetTester tester) async {
    ThemeMode currentTheme = ThemeMode.dark;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: currentTheme,
        home: CelestialBackdrop(
          animate: false,
          child: SadhanaScreen(
            onThemeChanged: (m) => currentTheme = m,
          ),
        ),
      ),
    );

    expect(find.text('SADHANA & JAPA MALA'), findsOneWidget);
    expect(find.text('/ 108 BEADS'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('mala_bead_count'))).data,
      '0',
    );

    await tester.tap(find.text('Tap to Chant'));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('mala_bead_count'))).data,
      '1',
    );
  });
}
