import 'package:dharma_daily/data/prefs_service.dart';
import 'package:dharma_daily/models/models.dart';
import 'package:dharma_daily/services/sadhana_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  group('SadhanaService Retention & Mala Tests', () {
    test('Streak increments once per day and resets after missed day',
        () async {
      final d1 = DateTime(2026, 12, 20, 9, 0);
      await SadhanaService.recordActivity('verse', now: d1);
      expect(SadhanaService.getStreakCount(now: d1), 1);
      expect(PrefsService.punyaPoints, greaterThan(0));

      // Same day second activity does not double-increment streak
      final d1Later = DateTime(2026, 12, 20, 18, 0);
      await SadhanaService.recordActivity('panchang', now: d1Later);
      expect(SadhanaService.getStreakCount(now: d1Later), 1);

      // Next consecutive day increments streak to 2
      final d2 = DateTime(2026, 12, 21, 8, 0);
      await SadhanaService.recordActivity('verse', now: d2);
      expect(SadhanaService.getStreakCount(now: d2), 2);

      // Skipping a day resets active streak on query and next activity starts at 1
      final d4 = DateTime(2026, 12, 23, 10, 0);
      expect(SadhanaService.getStreakCount(now: d4), 0);
      await SadhanaService.recordActivity('verse', now: d4);
      expect(SadhanaService.getStreakCount(now: d4), 1);
    });

    test('Completing 108 beads rolls over Mala counter and awards bonus Punya',
        () async {
      await PrefsService.setCurrentMalaBeads(107);
      final beforePunya = PrefsService.punyaPoints;

      final result = await SadhanaService.incrementMalaBead(
        now: DateTime(2026, 12, 28, 10, 0),
      );
      expect(result.completedMala, isTrue);
      expect(result.currentBeads, 0);
      expect(result.totalMalas, 1);
      expect(PrefsService.punyaPoints, greaterThan(beforePunya));
    });

    test('Verse pulse countdown stays positive within configured 5-6h window',
        () async {
      final now = DateTime(2026, 12, 28, 10, 0);
      await SadhanaService.drawNextVerse(
        poolLength: 50,
        intervalHours: 6,
        now: now,
      );
      final rem = SadhanaService.getNextVersePulseRemaining(now: now);
      expect(rem.inHours, 6);
      expect(
          SadhanaService.getCurrentMilestoneBadge(streak: 7).title, 'Nishtha');
    });

    test('Verse pool selection yields deterministic valid verse', () async {
      final pool = [
        Verse(
          number: 1,
          sanskrit: 'ॐ',
          transliteration: 'Om',
          translation: 'Sacred sound',
          meaning: 'Source',
        ),
        Verse(
          number: 2,
          sanskrit: 'शान्तिः',
          transliteration: 'Shantih',
          translation: 'Peace',
          meaning: 'Calm',
        ),
      ];
      final v = SadhanaService.getActivePulseVerse(pool: pool);
      expect(v.sanskrit, isNotEmpty);
    });
  });
}
