import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';

class VerseNotificationPayload {
  final String title;
  final String body;

  const VerseNotificationPayload({
    required this.title,
    required this.body,
  });
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static bool _tzInitialized = false;

  static const String _verseChannelId = 'dharma_verse_pulse';
  static const String _verseChannelName = 'Verse Time Reminders';
  static const String _panchangChannelId = 'dharma_panchang_daily';
  static const String _panchangChannelName = 'Daily Panchang & Muhurta';

  static void _ensureTimezone() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (_) {
      // Fallback to UTC if location lookup fails in restricted environments
    }
    _tzInitialized = true;
  }

  static Future<void> init({bool requestPermissions = true}) async {
    if (_initialized) return;
    try {
      _ensureTimezone();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );

      await _plugin.initialize(settings);

      if (requestPermissions) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      }
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  /// Generates [count] upcoming notification timestamps at [intervalHours]
  /// spacing while respecting quiet hours (22:00 - 06:00).
  static List<DateTime> computeVersePulseSlots({
    required DateTime from,
    int intervalHours = 6,
    int count = 6,
  }) {
    final safeInterval = intervalHours.clamp(4, 12);
    final slots = <DateTime>[];
    var cursor = from;

    for (int i = 0; i < count; i++) {
      cursor = cursor.add(Duration(hours: safeInterval));
      // Shift out of quiet sleep hours (22:00 - 05:59) to 06:30 next morning
      if (cursor.hour >= 22) {
        final nextDay = cursor.add(const Duration(days: 1));
        cursor = DateTime(nextDay.year, nextDay.month, nextDay.day, 6, 30);
      } else if (cursor.hour < 6) {
        cursor = DateTime(cursor.year, cursor.month, cursor.day, 6, 30);
      }
      slots.add(cursor);
    }
    return slots;
  }

  static VerseNotificationPayload buildVersePulsePayload({
    required Verse verse,
    int streakCount = 0,
  }) {
    final streakTag = streakCount > 0 ? '🔥 ${streakCount}d streak • ' : '';
    final preview = verse.translation.length > 95
        ? '${verse.translation.substring(0, 92)}...'
        : verse.translation;
    return VerseNotificationPayload(
      title: '✨ Verse Time — Shloka ${verse.number}',
      body: '$streakTag$preview',
    );
  }

  static Future<void> scheduleAllHooks({
    required int intervalHours,
    required bool versePulseEnabled,
    required bool panchangEnabled,
    required bool eveningSadhanaEnabled,
    required bool festivalEnabled,
    required List<Verse> versePool,
    PanchangDay? todayPanchang,
    int streakCount = 0,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
      _ensureTimezone();

      final now = DateTime.now();

      // 1. 5-6 Hour Verse Time Pulse Queue (schedules next 6 pulses)
      if (versePulseEnabled && versePool.isNotEmpty) {
        final slots = computeVersePulseSlots(
          from: now,
          intervalHours: intervalHours,
          count: 6,
        );
        for (int i = 0; i < slots.length; i++) {
          final verse = versePool[(now.day + i) % versePool.length];
          final payload = buildVersePulsePayload(
            verse: verse,
            streakCount: streakCount,
          );
          await _scheduleOne(
            id: 100 + i,
            title: payload.title,
            body: payload.body,
            when: slots[i],
            channelId: _verseChannelId,
            channelName: _verseChannelName,
          );
        }
      }

      // 2. Morning Panchang & Muhurta Brief (06:15 daily)
      if (panchangEnabled) {
        var morning = DateTime(now.year, now.month, now.day, 6, 15);
        if (!morning.isAfter(now)) {
          morning = morning.add(const Duration(days: 1));
        }
        final tithiSummary = todayPanchang != null
            ? '${todayPanchang.tithi} • ${todayPanchang.nakshatra} • Rahu Kaal ${todayPanchang.rahuKaal}'
            : 'Check today\'s Tithi, Nakshatra, Abhijit Muhurta & Choghadiya.';
        await _scheduleOne(
          id: 201,
          title: '🌅 Suprabhatam — Today\'s Panchang',
          body: tithiSummary,
          when: morning,
          channelId: _panchangChannelId,
          channelName: _panchangChannelName,
          dailyRepeat: true,
        );
      }

      // 3. Evening Sadhana & Streak Keeper (19:30 daily)
      if (eveningSadhanaEnabled) {
        var evening = DateTime(now.year, now.month, now.day, 19, 30);
        if (!evening.isAfter(now)) {
          evening = evening.add(const Duration(days: 1));
        }
        final body = streakCount > 0
            ? 'Protect your $streakCount-day Dharma streak — light a mental lamp with 1 shloka or 27 Mala beads.'
            : 'Pause for Sandhya: read 1 daily shloka or offer an evening Aarti.';
        await _scheduleOne(
          id: 202,
          title: '🪔 Sandhya & Streak Check-in',
          body: body,
          when: evening,
          channelId: _verseChannelId,
          channelName: _verseChannelName,
          dailyRepeat: true,
        );
      }

      // 4. Upcoming Festival / Ekadashi alert
      if (festivalEnabled &&
          todayPanchang != null &&
          todayPanchang.special.isNotEmpty) {
        var specialSlot = DateTime(now.year, now.month, now.day, 8, 30);
        if (specialSlot.isAfter(now)) {
          await _scheduleOne(
            id: 203,
            title: '🪷 Sacred Observance Today',
            body: todayPanchang.special.join(' • '),
            when: specialSlot,
            channelId: _panchangChannelId,
            channelName: _panchangChannelName,
          );
        }
      }
    } catch (e) {
      debugPrint('Notification scheduling skipped: $e');
    }
  }

  static Future<void> _scheduleOne({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required String channelId,
    required String channelName,
    bool dailyRepeat = false,
  }) async {
    final tzWhen = tz.TZDateTime.from(when, tz.local);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzWhen,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: dailyRepeat ? DateTimeComponents.time : null,
    );
  }

  static Future<void> sendInstantTestVersePulse({
    required Verse verse,
    int streakCount = 0,
  }) async {
    if (!_initialized) {
      await init(requestPermissions: true);
    }
    try {
      final payload = buildVersePulsePayload(
        verse: verse,
        streakCount: streakCount,
      );
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _verseChannelId,
          _verseChannelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(999, payload.title, payload.body, details);
    } catch (e) {
      debugPrint('Instant notification preview skipped: $e');
    }
  }

  static Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
