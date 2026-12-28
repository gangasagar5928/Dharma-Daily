import 'package:dharma_daily/models/panchang_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PanchangEngine Continuous Ephemeris Tests', () {
    test('Computes valid PanchangDay for dates beyond 2027-03-31', () {
      final day = PanchangEngine.computeForDate(DateTime(2027, 8, 15));
      expect(day.date, '2027-08-15');
      expect(day.weekday, 'Sunday');
      expect(day.paksha, anyOf('Shukla', 'Krishna'));
      expect(day.tithi, isNotEmpty);
      expect(day.nakshatra, isNotEmpty);
      expect(day.yoga, isNotEmpty);
      expect(day.karan, isNotEmpty);
      expect(day.rahuKaal, contains(' - '));
      expect(day.abhijitMuhurta, contains(' - '));
      expect(day.hinduMonth, isNotEmpty);
      expect(day.sunLon, greaterThanOrEqualTo(0.0));
      expect(day.sunLon, lessThan(360.0));
      expect(day.moonLon, greaterThanOrEqualTo(0.0));
      expect(day.moonLon, lessThan(360.0));
    });

    test('Sunrise occurs before sunset across summer and winter solstices', () {
      final summer =
          PanchangEngine.estimateSunriseSunset(DateTime(2027, 6, 21));
      final winter =
          PanchangEngine.estimateSunriseSunset(DateTime(2027, 12, 21));

      expect(summer.sunrise.isBefore(summer.sunset), isTrue);
      expect(winter.sunrise.isBefore(winter.sunset), isTrue);
      expect(
        summer.sunset.difference(summer.sunrise).inMinutes,
        greaterThan(winter.sunset.difference(winter.sunrise).inMinutes),
      );
    });

    test(
        'South India Amanta mode shifts Krishna Paksha month label relative to North Purnimanta',
        () {
      // Pick a Krishna Paksha date where moon-sun diff > 180 deg
      final testDate = DateTime(2027, 9, 25);
      final north = PanchangEngine.computeForDate(
        testDate,
        region: 'North India',
      );
      final south = PanchangEngine.computeForDate(
        testDate,
        region: 'South India',
      );
      expect(north.paksha, 'Krishna');
      expect(south.paksha, 'Krishna');
      expect(north.hinduMonth, isNot(south.hinduMonth));
    });
  });
}
