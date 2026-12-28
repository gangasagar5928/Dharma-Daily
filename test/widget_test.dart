import 'package:dharma_daily/data/prefs_service.dart';
import 'package:dharma_daily/main.dart';
import 'package:dharma_daily/models/models.dart';
import 'package:dharma_daily/screens/bookmarks_screen.dart';
import 'package:dharma_daily/screens/leaderboard_screen.dart';
import 'package:dharma_daily/screens/onboarding_screen.dart';
import 'package:dharma_daily/screens/sadhana_screen.dart';
import 'package:dharma_daily/screens/timeline_screen.dart';
import 'package:dharma_daily/services/leaderboard_service.dart';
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

  testWidgets('Onboarding, Timeline, and Bookmarks screens render cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: OnboardingScreen(onFinished: () {}),
      ),
    );
    expect(find.text('Welcome to Dharma Daily'), findsOneWidget);
    await tester.tap(find.text('Continue →'));
    await tester.pumpAndSettle();
    expect(find.text('Pick Your Interests'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TimelineScreen(date: DateTime(2026, 12, 28)),
      ),
    );
    expect(find.text('DAY TIMELINE'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: BookmarksScreen(),
      ),
    );
    expect(find.text('SAVED SANCTUARY'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: LeaderboardScreen(
          initialSnapshot: LeaderboardSnapshot(
            period: 'daily',
            istDate: '2026-12-28',
            totalParticipants: 2,
            isOfflineFallback: false,
            entries: const [
              LeaderboardEntry(
                rank: 1,
                deviceId: 'dd-top1',
                displayName: 'Arjun',
                avatarIndex: 0,
                region: 'North India',
                rankTitle: 'Tapasvi',
                streak: 108,
                totalMalas: 50,
                score: 420,
                isCurrentUser: false,
              ),
              LeaderboardEntry(
                rank: 2,
                deviceId: 'dd-self',
                displayName: 'Seeker',
                avatarIndex: 1,
                region: 'North India',
                rankTitle: 'Jijnasu',
                streak: 1,
                totalMalas: 0,
                score: 30,
                isCurrentUser: true,
              ),
            ],
            callerEntry: const LeaderboardEntry(
              rank: 2,
              deviceId: 'dd-self',
              displayName: 'Seeker',
              avatarIndex: 1,
              region: 'North India',
              rankTitle: 'Jijnasu',
              streak: 1,
              totalMalas: 0,
              score: 30,
              isCurrentUser: true,
            ),
          ),
        ),
      ),
    );
    expect(find.text('SANGHA LEADERBOARD'), findsOneWidget);
    expect(find.text('Arjun'), findsOneWidget);
    expect(find.text('Seeker (You)'), findsOneWidget);
    expect(find.byTooltip('Backend Endpoint'), findsNothing);
    expect(find.text('Export JSON'), findsNothing);

    final parsed = Verse.fromJson({
      'num': 47,
      'sanskrit': 'कर्मण्येवाधिकारस्ते',
      'translation': 'Right to action alone',
    });
    expect(parsed.number, 47);

    // Verify back button prompts "Do you want to exit?" instead of closing in 1 press
    await PrefsService.setOnboardingComplete(true);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: MainNavigationScreen(onThemeChanged: (_) {}),
      ),
    );
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Exit Dharma Daily?'), findsOneWidget);
    expect(find.text('Do you want to exit?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Do you want to exit?'), findsNothing);
  });
}
