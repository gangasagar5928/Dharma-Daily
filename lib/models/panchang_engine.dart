import 'dart:math' as math;
import 'abhijit_muhurta.dart';
import 'models.dart';
import 'nakshatra_pada.dart';
import 'rahu_kaal_helper.dart';

class SunriseSunsetTimes {
  final DateTime sunrise;
  final DateTime sunset;

  const SunriseSunsetTimes({required this.sunrise, required this.sunset});
}

class PanchangEngine {
  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _tithiNames = [
    'Pratipada',
    'Dwitiya',
    'Tritiya',
    'Chaturthi',
    'Panchami',
    'Shashthi',
    'Saptami',
    'Ashtami',
    'Navami',
    'Dashami',
    'Ekadashi',
    'Dwadashi',
    'Trayodashi',
    'Chaturdashi',
    'Purnima',
    'Pratipada',
    'Dwitiya',
    'Tritiya',
    'Chaturthi',
    'Panchami',
    'Shashthi',
    'Saptami',
    'Ashtami',
    'Navami',
    'Dashami',
    'Ekadashi',
    'Dwadashi',
    'Trayodashi',
    'Chaturdashi',
    'Amavasya',
  ];

  static const List<String> _yogas = [
    'Vishkumbha',
    'Priti',
    'Ayushman',
    'Saubhagya',
    'Shobhana',
    'Atiganda',
    'Sukarma',
    'Dhriti',
    'Shula',
    'Ganda',
    'Vriddhi',
    'Dhruva',
    'Vyaghata',
    'Harshana',
    'Vajra',
    'Siddhi',
    'Vyatipata',
    'Variyan',
    'Parigha',
    'Shiva',
    'Siddha',
    'Sadhya',
    'Shubha',
    'Shukla',
    'Brahma',
    'Indra',
    'Vaidhriti',
  ];

  static const List<String> _movableKaranas = [
    'Bava',
    'Balava',
    'Kaulava',
    'Taitila',
    'Gara',
    'Vanija',
    'Vishti',
  ];

  static const List<String> _hinduMonths = [
    'Chaitra',
    'Vaishakha',
    'Jyeshtha',
    'Ashadha',
    'Shravana',
    'Bhadrapada',
    'Ashwin',
    'Kartika',
    'Margashirsha',
    'Pausha',
    'Magha',
    'Phalguna',
  ];

  static double _normDeg(double deg) {
    final res = deg % 360.0;
    return res < 0 ? res + 360.0 : res;
  }

  static double _degToRad(double deg) => deg * math.pi / 180.0;

  static double _radToDeg(double rad) => rad * 180.0 / math.pi;

  /// Estimates sunrise & sunset for Ujjain/India standard latitude (23.18° N).
  static SunriseSunsetTimes estimateSunriseSunset(
    DateTime date, {
    String region = 'North India',
  }) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    // Latitude and longitude minute offset for broad Indian region feel
    double latDeg = 23.18;
    int lonOffsetMin = 0;
    if (region.contains('South')) {
      latDeg = 13.08;
      lonOffsetMin = -18;
    } else if (region.contains('Gujarat') || region.contains('West')) {
      latDeg = 23.02;
      lonOffsetMin = 24;
    }

    // Approximate solar declination
    final declDeg =
        23.44 * math.sin(_degToRad((360.0 / 365.0) * (dayOfYear - 81)));
    final latRad = _degToRad(latDeg);
    final declRad = _degToRad(declDeg);
    final cosHa = (-math.tan(latRad) * math.tan(declRad)).clamp(-0.99, 0.99);
    final halfDayMin = (_radToDeg(math.acos(cosHa)) * 4.0).round();

    // Solar noon near 12:22 IST adjusted slightly for region
    final solarNoon = DateTime(date.year, date.month, date.day, 12, 22)
        .add(Duration(minutes: lonOffsetMin));

    return SunriseSunsetTimes(
      sunrise: solarNoon.subtract(Duration(minutes: halfDayMin)),
      sunset: solarNoon.add(Duration(minutes: halfDayMin)),
    );
  }

  /// Computes a full offline sidereal PanchangDay for any date (2024-2035+).
  static PanchangDay computeForDate(
    DateTime date, {
    String region = 'North India',
  }) {
    // Evaluate at 06:00 IST (00:30 UTC)
    final utcInstant = DateTime.utc(date.year, date.month, date.day, 0, 30);
    // Days since J2000.0 (2000-01-01 12:00 UTC)
    final j2000 = DateTime.utc(2000, 1, 1, 12, 0);
    final d = utcInstant.difference(j2000).inMinutes / 1440.0;

    // Lahiri ayanamsa around 2026-2030
    final ayanamsa = 23.853 + (d / 36525.0) * 1.396;

    // Mean & true Sun longitude (tropical -> sidereal)
    final gSun = _normDeg(357.529 + 0.98560028 * d);
    final qSun = _normDeg(280.459 + 0.98564736 * d);
    final lSunTrop = _normDeg(
      qSun +
          1.915 * math.sin(_degToRad(gSun)) +
          0.020 * math.sin(_degToRad(2 * gSun)),
    );
    final sunLon = _normDeg(lSunTrop - ayanamsa);

    // Mean & true Moon longitude (tropical -> sidereal)
    final l0 = _normDeg(218.316 + 13.176396 * d);
    final mMoon = _normDeg(134.963 + 13.064993 * d);
    final fMoon = _normDeg(93.272 + 13.229350 * d);
    final dElong = _normDeg(l0 - qSun);

    final lMoonTrop = _normDeg(
      l0 +
          6.289 * math.sin(_degToRad(mMoon)) +
          1.274 * math.sin(_degToRad(2 * dElong - mMoon)) +
          0.658 * math.sin(_degToRad(2 * dElong)) +
          0.214 * math.sin(_degToRad(2 * mMoon)) -
          0.186 * math.sin(_degToRad(gSun)) -
          0.114 * math.sin(_degToRad(2 * fMoon)),
    );
    final moonLon = _normDeg(lMoonTrop - ayanamsa);

    // Tithi (0..29)
    final elong = _normDeg(moonLon - sunLon);
    final tithiIdx = (elong / 12.0).floor().clamp(0, 29);
    final paksha = tithiIdx < 15 ? 'Shukla' : 'Krishna';
    final tithiName = _tithiNames[tithiIdx];
    final tithiLabel = '$paksha $tithiName';

    // Nakshatra via existing NakshatraPada
    final nakPada = NakshatraPada.calculate(moonLon);

    // Yoga (27 yogas)
    final yogaSum = _normDeg(sunLon + moonLon);
    final yogaIdx = (yogaSum / (360.0 / 27.0)).floor().clamp(0, 26);
    final yoga = _yogas[yogaIdx];

    // Karana (60 half-tithis per lunar month)
    final halfTithiIdx = (elong / 6.0).floor().clamp(0, 59);
    String karan;
    if (halfTithiIdx == 0) {
      karan = 'Kimstughna';
    } else if (halfTithiIdx == 57) {
      karan = 'Shakuni';
    } else if (halfTithiIdx == 58) {
      karan = 'Chatushpada';
    } else if (halfTithiIdx == 59) {
      karan = 'Naga';
    } else {
      karan = _movableKaranas[(halfTithiIdx - 1) % 7];
    }

    // Hindu lunar month (solar sign of previous new moon approximated from sunLon & elong)
    final newMoonSunLon = _normDeg(sunLon - (elong / 360.0) * 29.53);
    int masaIdx = ((newMoonSunLon / 30.0).floor() + 1) % 12;
    // In Purnimanta (North India), Krishna Paksha starts the NEXT Hindu month
    if (paksha == 'Krishna' &&
        !region.contains('South') &&
        !region.contains('Gujarat')) {
      masaIdx = (masaIdx + 1) % 12;
    }
    final hinduMonth = _hinduMonths[masaIdx];

    // Timings
    final sunTimes = estimateSunriseSunset(date, region: region);
    final rahu = RahuKaalHelper.calculate(
      date: date,
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
    );
    final abhijit = AbhijitMuhurtaCalculator.calculate(
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
      weekday: date.weekday,
    );

    final special = <String>[];
    if (tithiName == 'Ekadashi') special.add('$paksha Ekadashi Vrata');
    if (tithiName == 'Purnima') special.add('Purnima Sacred Moon');
    if (tithiName == 'Amavasya') special.add('Amavasya Tarpan');
    if (tithiName == 'Trayodashi') special.add('Pradosh Vrata');
    if (tithiName == 'Chaturthi' && paksha == 'Krishna') {
      special.add('Sankashti Chaturthi');
    }

    final dateStr =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return PanchangDay(
      date: dateStr,
      weekday: _weekdays[(date.weekday - 1) % 7],
      paksha: paksha,
      tithi: tithiLabel,
      tithiName: tithiName,
      nakshatra: nakPada.nakshatraName,
      yoga: yoga,
      karan: karan,
      rahuKaal: rahu.formattedRange,
      abhijitMuhurta: '${abhijit['startTime']} - ${abhijit['endTime']}',
      hinduMonth: hinduMonth,
      special: special,
      sunLon: sunLon,
      moonLon: moonLon,
    );
  }
}
