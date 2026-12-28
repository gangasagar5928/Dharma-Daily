import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String get region =>
      _prefs?.getString('panchang_region') ?? 'North India';

  static Future<void> setRegion(String region) async {
    await _prefs?.setString('panchang_region', region);
  }

  static List<String> get bookmarkedVerses =>
      _prefs?.getStringList('bookmarked_verses') ?? [];

  static Future<void> toggleBookmark(String verseId) async {
    final list = List<String>.from(bookmarkedVerses);
    if (list.contains(verseId)) {
      list.remove(verseId);
    } else {
      list.add(verseId);
    }
    await _prefs?.setStringList('bookmarked_verses', list);
  }

  static bool isBookmarked(String verseId) {
    return bookmarkedVerses.contains(verseId);
  }

  static List<String> get favoriteTraditions =>
      _prefs?.getStringList('fav_traditions') ?? [];

  static Future<void> toggleFavoriteTradition(String id) async {
    final list = List<String>.from(favoriteTraditions);
    if (list.contains(id)) {
      list.remove(id);
    } else {
      list.add(id);
    }
    await _prefs?.setStringList('fav_traditions', list);
  }

  static bool isFavoriteTradition(String id) {
    return favoriteTraditions.contains(id);
  }

  // Notification Preferences
  static bool get panchangAlert => _prefs?.getBool('panchang_alert') ?? true;
  static Future<void> setPanchangAlert(bool value) async =>
      await _prefs?.setBool('panchang_alert', value);

  static bool get shlokaAlert => _prefs?.getBool('shloka_alert') ?? true;
  static Future<void> setShlokaAlert(bool value) async =>
      await _prefs?.setBool('shloka_alert', value);

  static bool get festivalAlert => _prefs?.getBool('festival_alert') ?? true;
  static Future<void> setFestivalAlert(bool value) async =>
      await _prefs?.setBool('festival_alert', value);

  static bool get eveningReminderAlert =>
      _prefs?.getBool('evening_reminder_alert') ?? true;
  static Future<void> setEveningReminderAlert(bool value) async =>
      await _prefs?.setBool('evening_reminder_alert', value);

  static int get versePulseIntervalHours =>
      _prefs?.getInt('verse_pulse_interval_hours') ?? 6;
  static Future<void> setVersePulseIntervalHours(int hours) async =>
      await _prefs?.setInt('verse_pulse_interval_hours', hours.clamp(4, 12));

  static int get nextVersePulseEpochMs =>
      _prefs?.getInt('next_verse_pulse_epoch_ms') ?? 0;
  static Future<void> setNextVersePulseEpochMs(int epochMs) async =>
      await _prefs?.setInt('next_verse_pulse_epoch_ms', epochMs);

  // Theme Preference (0: System, 1: Dark, 2: Light)
  static int get themeModeIndex =>
      _prefs?.getInt('theme_mode') ?? 1; // Default Dark Celestial Glass
  static Future<void> setThemeModeIndex(int index) async =>
      await _prefs?.setInt('theme_mode', index);

  // Reading Progress Persistence
  static String getLastReadScripture() =>
      _prefs?.getString('last_read_scripture') ?? 'bhagavad_gita';

  static int getLastReadChapter(String scriptureId) =>
      _prefs?.getInt('last_chapter_$scriptureId') ?? 1;

  static int getLastReadVerse(String scriptureId) =>
      _prefs?.getInt('last_verse_$scriptureId') ?? 1;

  static Future<void> saveReadingProgress({
    required String scriptureId,
    required int chapter,
    required int verse,
  }) async {
    await _prefs?.setString('last_read_scripture', scriptureId);
    await _prefs?.setInt('last_chapter_$scriptureId', chapter);
    await _prefs?.setInt('last_verse_$scriptureId', verse);
  }

  static double get readerFontSize =>
      _prefs?.getDouble('reader_font_size') ?? 17.0;
  static Future<void> setReaderFontSize(double size) async =>
      await _prefs?.setDouble('reader_font_size', size.clamp(13.0, 26.0));

  // Sadhana, Streaks & Mala Japa Persistence
  static int get streakCount => _prefs?.getInt('sadhana_streak_count') ?? 0;
  static Future<void> setStreakCount(int count) async =>
      await _prefs?.setInt('sadhana_streak_count', count);

  static String get lastActiveDate =>
      _prefs?.getString('sadhana_last_active_date') ?? '';
  static Future<void> setLastActiveDate(String isoDate) async =>
      await _prefs?.setString('sadhana_last_active_date', isoDate);

  static int get punyaPoints => _prefs?.getInt('sadhana_punya_points') ?? 0;
  static Future<void> setPunyaPoints(int pts) async =>
      await _prefs?.setInt('sadhana_punya_points', pts);

  static int get totalMalas => _prefs?.getInt('sadhana_total_malas') ?? 0;
  static Future<void> setTotalMalas(int count) async =>
      await _prefs?.setInt('sadhana_total_malas', count);

  static int get currentMalaBeads =>
      _prefs?.getInt('sadhana_current_mala_beads') ?? 0;
  static Future<void> setCurrentMalaBeads(int beads) async =>
      await _prefs?.setInt('sadhana_current_mala_beads', beads);

  static String get selectedMantraId =>
      _prefs?.getString('sadhana_selected_mantra_id') ?? 'om_namah_shivaya';
  static Future<void> setSelectedMantraId(String id) async =>
      await _prefs?.setString('sadhana_selected_mantra_id', id);

  static String get sadhanaChecklistDate =>
      _prefs?.getString('sadhana_checklist_date') ?? '';
  static Future<void> setSadhanaChecklistDate(String date) async =>
      await _prefs?.setString('sadhana_checklist_date', date);

  static List<String> get sadhanaTasksDone =>
      _prefs?.getStringList('sadhana_tasks_done') ?? [];
  static Future<void> setSadhanaTasksDone(List<String> tasks) async =>
      await _prefs?.setStringList('sadhana_tasks_done', tasks);

  static int get lastVerseDrawIndex =>
      _prefs?.getInt('last_verse_draw_index') ?? 0;
  static Future<void> setLastVerseDrawIndex(int idx) async =>
      await _prefs?.setInt('last_verse_draw_index', idx);

  // Onboarding, Profile & Personalization Preferences
  static bool get onboardingComplete =>
      _prefs?.getBool('onboarding_complete') ?? false;
  static Future<void> setOnboardingComplete(bool done) async =>
      await _prefs?.setBool('onboarding_complete', done);

  static String get userName => _prefs?.getString('user_name') ?? 'Seeker';
  static Future<void> setUserName(String name) async => await _prefs?.setString(
      'user_name', name.trim().isEmpty ? 'Seeker' : name.trim());

  static int get userAvatarIndex => _prefs?.getInt('user_avatar_index') ?? 0;
  static Future<void> setUserAvatarIndex(int idx) async =>
      await _prefs?.setInt('user_avatar_index', idx.clamp(0, 5));

  static List<String> get userInterests =>
      _prefs?.getStringList('user_interests') ??
      ['Bhagavad Gita', 'Daily Panchang', 'Japa Meditation'];
  static Future<void> setUserInterests(List<String> list) async =>
      await _prefs?.setStringList('user_interests', list);
}
