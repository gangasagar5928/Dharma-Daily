import '../data/prefs_service.dart';
import '../models/models.dart';

class SadhanaMilestone {
  final String title;
  final String subtitle;
  final int requiredDays;

  const SadhanaMilestone({
    required this.title,
    required this.subtitle,
    required this.requiredDays,
  });
}

class MalaTapResult {
  final int currentBeads;
  final int totalMalas;
  final bool completedMala;

  const MalaTapResult({
    required this.currentBeads,
    required this.totalMalas,
    required this.completedMala,
  });
}

class SadhanaService {
  static const int malaSize = 108;

  static const List<SadhanaMilestone> milestones = [
    SadhanaMilestone(
      title: 'Jijnasu',
      subtitle: 'Begin your daily rhythm',
      requiredDays: 0,
    ),
    SadhanaMilestone(
      title: 'Arambha',
      subtitle: '3 consecutive days of Dharma',
      requiredDays: 3,
    ),
    SadhanaMilestone(
      title: 'Nishtha',
      subtitle: '7 days of steady reflection',
      requiredDays: 7,
    ),
    SadhanaMilestone(
      title: 'Sadhaka',
      subtitle: '21 days — habit crystallized',
      requiredDays: 21,
    ),
    SadhanaMilestone(
      title: 'Tapasvi',
      subtitle: '108 days of luminous devotion',
      requiredDays: 108,
    ),
  ];

  static String _dayKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static int getStreakCount({DateTime? now}) {
    final current = now ?? DateTime.now();
    final savedDate = PrefsService.lastActiveDate;
    final storedStreak = PrefsService.streakCount;
    if (savedDate.isEmpty || storedStreak <= 0) return 0;

    final today = DateTime(current.year, current.month, current.day);
    final last = DateTime.tryParse(savedDate);
    if (last == null) return 0;
    final lastDay = DateTime(last.year, last.month, last.day);
    final diff = today.difference(lastDay).inDays;

    if (diff <= 1) return storedStreak;
    return 0;
  }

  static Future<void> recordActivity(
    String activityKey, {
    int punyaReward = 10,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final todayKey = _dayKey(current);
    final lastDate = PrefsService.lastActiveDate;

    int nextStreak = PrefsService.streakCount;
    if (lastDate.isEmpty) {
      nextStreak = 1;
    } else if (lastDate != todayKey) {
      final last = DateTime.tryParse(lastDate);
      if (last != null) {
        final todayDay = DateTime(current.year, current.month, current.day);
        final lastDay = DateTime(last.year, last.month, last.day);
        final diff = todayDay.difference(lastDay).inDays;
        nextStreak = diff == 1 ? (nextStreak + 1) : 1;
      } else {
        nextStreak = 1;
      }
    }

    await PrefsService.setStreakCount(nextStreak);
    await PrefsService.setLastActiveDate(todayKey);

    // Checklist tracking
    final tasks = getTodayCompletedTasks(now: current);
    final isNewTask = !tasks.contains(activityKey);
    final earned = isNewTask ? punyaReward : 2;
    if (isNewTask) {
      tasks.add(activityKey);
      await PrefsService.setSadhanaChecklistDate(todayKey);
      await PrefsService.setSadhanaTasksDone(tasks);
    }
    await PrefsService.setPunyaPoints(PrefsService.punyaPoints + earned);
    await PrefsService.addDailyPunyaPoints(earned, now: current);
    await PrefsService.setLeaderboardPendingSync(true);
  }

  static List<String> getTodayCompletedTasks({DateTime? now}) {
    final todayKey = _dayKey(now ?? DateTime.now());
    if (PrefsService.sadhanaChecklistDate != todayKey) {
      return [];
    }
    return List<String>.from(PrefsService.sadhanaTasksDone);
  }

  static Future<MalaTapResult> incrementMalaBead({DateTime? now}) async {
    int beads = PrefsService.currentMalaBeads + 1;
    int malas = PrefsService.totalMalas;
    bool completed = false;

    if (beads >= malaSize) {
      beads = 0;
      malas += 1;
      completed = true;
      await PrefsService.setTotalMalas(malas);
      await PrefsService.setPunyaPoints(PrefsService.punyaPoints + 54);
      await PrefsService.addDailyPunyaPoints(54, now: now);
      await recordActivity('mala', punyaReward: 25, now: now);
    } else if (beads % 27 == 0) {
      await recordActivity('mala_quarter', punyaReward: 5, now: now);
    }

    await PrefsService.setCurrentMalaBeads(beads);
    return MalaTapResult(
      currentBeads: beads,
      totalMalas: malas,
      completedMala: completed,
    );
  }

  static Future<void> resetCurrentMala() async {
    await PrefsService.setCurrentMalaBeads(0);
  }

  static SadhanaMilestone getCurrentMilestoneBadge({int? streak}) {
    final s = streak ?? getStreakCount();
    SadhanaMilestone active = milestones.first;
    for (final m in milestones) {
      if (s >= m.requiredDays) {
        active = m;
      }
    }
    return active;
  }

  static Duration getNextVersePulseRemaining({DateTime? now}) {
    final current = now ?? DateTime.now();
    final targetMs = PrefsService.nextVersePulseEpochMs;
    if (targetMs <= 0) {
      return Duration(hours: PrefsService.versePulseIntervalHours);
    }
    final target = DateTime.fromMillisecondsSinceEpoch(targetMs);
    final diff = target.difference(current);
    if (diff.isNegative) {
      return Duration.zero;
    }
    return diff;
  }

  static Future<int> drawNextVerse({
    required int poolLength,
    int? intervalHours,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final hours = intervalHours ?? PrefsService.versePulseIntervalHours;
    final nextIdx =
        poolLength > 0 ? (PrefsService.lastVerseDrawIndex + 1) % poolLength : 0;

    await PrefsService.setLastVerseDrawIndex(nextIdx);
    await PrefsService.setNextVersePulseEpochMs(
      current.add(Duration(hours: hours)).millisecondsSinceEpoch,
    );
    await recordActivity('verse', punyaReward: 10, now: current);
    return nextIdx;
  }

  static Verse getActivePulseVerse({required List<Verse> pool}) {
    if (pool.isEmpty) {
      return Verse(
        number: 47,
        sanskrit: 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।',
        transliteration: 'Karmanye vadhikaraste ma phaleshu kadachana.',
        translation:
            'You have a right to perform your prescribed duties, never to the fruits of action.',
        meaning: 'Act wholeheartedly without anxiety over outcomes.',
      );
    }
    final idx = PrefsService.lastVerseDrawIndex % pool.length;
    return pool[idx];
  }
}
