import 'package:dharma_daily/models/models.dart';
import 'package:dharma_daily/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationService 5-6h Verse Pulse Scheduling Tests', () {
    test(
        'Generates upcoming Verse Time slots honoring 5-6h cadence and quiet hours',
        () {
      final start = DateTime(2026, 12, 28, 10, 0);
      final slots = NotificationService.computeVersePulseSlots(
        from: start,
        intervalHours: 6,
        count: 4,
      );

      expect(slots.length, 4);
      // 16:00, 22:00 (or shifted past quiet hours), next morning >= 06:00
      for (final slot in slots) {
        expect(slot.isAfter(start), isTrue);
        expect(slot.hour >= 6 && slot.hour < 22, isTrue,
            reason: 'Slot $slot fell inside quiet night hours 22:00-06:00');
      }
    });

    test(
        'Builds engaging notification payload with Sanskrit hook when verse provided',
        () {
      final verse = Verse(
        number: 47,
        sanskrit: 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।',
        transliteration: 'Karmanye vadhikaraste...',
        translation: 'You have a right to action alone, never to its fruits.',
        meaning: 'Act without anxiety.',
      );
      final payload = NotificationService.buildVersePulsePayload(
        verse: verse,
        streakCount: 5,
      );

      expect(payload.title, contains('Verse Time'));
      expect(payload.body, contains('5d'));
      expect(payload.body, contains('right to action alone'));
    });
  });
}
