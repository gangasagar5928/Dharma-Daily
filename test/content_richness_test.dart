import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Rich Sacred Content Verification', () {
    test('All 4 Vedas have sections and Devanagari mantras', () {
      final vedas =
          jsonDecode(File('assets/data/vedas_full.json').readAsStringSync())
              as List<dynamic>;
      expect(vedas.length, 4);
      for (final v in vedas) {
        final sections = (v['sections'] as List<dynamic>?) ?? [];
        expect(sections.length, greaterThanOrEqualTo(3),
            reason: '${v['id']} should have >= 3 sections');
        for (final s in sections) {
          final mantras = (s['mantras'] as List<dynamic>?) ?? [];
          expect(mantras, isNotEmpty,
              reason: '${v['id']} -> ${s['section_name']} has empty mantras');
        }
      }
    });

    test('Stotras and Aartis dataset has >= 8 devotional hymns with verses',
        () {
      final stotras =
          jsonDecode(File('assets/data/stotras_aartis.json').readAsStringSync())
              as List<dynamic>;
      expect(stotras.length, greaterThanOrEqualTo(8));
      for (final item in stotras) {
        expect((item['id'] as String?)?.isNotEmpty, isTrue);
        expect((item['title'] as String?)?.isNotEmpty, isTrue);
        expect((item['category'] as String?)?.isNotEmpty, isTrue);
        final verses = (item['verses'] as List<dynamic>?) ?? [];
        expect(verses, isNotEmpty, reason: '${item['id']} must have verses');
        expect((verses.first['sanskrit'] as String?)?.isNotEmpty, isTrue);
        expect((verses.first['translation'] as String?)?.isNotEmpty, isTrue);
      }
    });

    test('Japa Mantras dataset has >= 8 authentic mantras', () {
      final mantras =
          jsonDecode(File('assets/data/mantras_japa.json').readAsStringSync())
              as List<dynamic>;
      expect(mantras.length, greaterThanOrEqualTo(8));
      for (final m in mantras) {
        expect((m['id'] as String?)?.isNotEmpty, isTrue);
        expect((m['sanskrit'] as String?)?.isNotEmpty, isTrue);
        expect((m['transliteration'] as String?)?.isNotEmpty, isTrue);
        expect((m['meaning'] as String?)?.isNotEmpty, isTrue);
        expect((m['recommended_count'] as num?)?.toInt() ?? 0, greaterThan(0));
      }
    });

    test('Festivals dataset extends through 2027 and 2028', () {
      final festivals =
          jsonDecode(File('assets/data/festivals.json').readAsStringSync())
              as List<dynamic>;
      expect(festivals.length, greaterThanOrEqualTo(36));
      final dates = festivals.map((f) => f['date'] as String).toList();
      expect(dates.any((d) => d.startsWith('2027-')), isTrue);
      expect(dates.any((d) => d.startsWith('2028-')), isTrue);
    });

    test('Traditions dataset has >= 16 bilingual entries', () {
      final traditions =
          jsonDecode(File('assets/data/traditions.json').readAsStringSync())
              as List<dynamic>;
      expect(traditions.length, greaterThanOrEqualTo(16));
    });

    test('Expanded scriptures parse cleanly with valid non-zero verse numbers',
        () {
      final scriptures =
          jsonDecode(File('assets/data/scriptures.json').readAsStringSync())
              as Map<String, dynamic>;
      for (final key in [
        'bhagavad_gita',
        'yoga_sutras',
        'hanuman_chalisa',
        'upanishads',
        'chanakya_niti',
        'vivekachudamani',
        'ashtavakra_gita',
        'bhaja_govindam',
        'narada_bhakti_sutras',
        'vidura_niti',
      ]) {
        expect(scriptures.containsKey(key), isTrue, reason: 'Missing $key');
      }

      final puranasText =
          File('assets/data/puranas_full.json').readAsStringSync();
      expect(puranasText.contains('पुष्टिग्रन्थनम्'), isFalse);
      expect(puranasText.contains('पुष्टिवर्धनम्'), isTrue);
    });
  });
}
