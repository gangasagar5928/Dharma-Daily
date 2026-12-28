import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../data/prefs_service.dart';
import 'sadhana_service.dart';

class LeaderboardEntry {
  final int rank;
  final String deviceId;
  final String displayName;
  final int avatarIndex;
  final String region;
  final String rankTitle;
  final int streak;
  final int totalMalas;
  final int score;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.deviceId,
    required this.displayName,
    required this.avatarIndex,
    required this.region,
    required this.rankTitle,
    required this.streak,
    required this.totalMalas,
    required this.score,
    required this.isCurrentUser,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      deviceId: json['deviceId'] as String? ?? '',
      displayName: json['displayName'] as String? ?? 'Seeker',
      avatarIndex: (json['avatarIndex'] as num?)?.toInt() ?? 0,
      region: json['region'] as String? ?? 'North India',
      rankTitle: json['rankTitle'] as String? ?? 'Jijnasu',
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      totalMalas: (json['totalMalas'] as num?)?.toInt() ?? 0,
      score: (json['score'] as num?)?.toInt() ?? 0,
      isCurrentUser: json['isCurrentUser'] as bool? ?? false,
    );
  }
}

class LeaderboardSnapshot {
  final String period;
  final String istDate;
  final int totalParticipants;
  final List<LeaderboardEntry> entries;
  final LeaderboardEntry? callerEntry;
  final bool isOfflineFallback;

  const LeaderboardSnapshot({
    required this.period,
    required this.istDate,
    required this.totalParticipants,
    required this.entries,
    required this.callerEntry,
    required this.isOfflineFallback,
  });

  factory LeaderboardSnapshot.fromJson(
    Map<String, dynamic> json, {
    bool isOfflineFallback = false,
  }) {
    final rawEntries = (json['entries'] as List<dynamic>?) ?? [];
    final callerJson = json['callerEntry'] as Map<String, dynamic>?;
    return LeaderboardSnapshot(
      period: json['period'] as String? ?? 'daily',
      istDate: json['istDate'] as String? ?? '',
      totalParticipants: (json['totalParticipants'] as num?)?.toInt() ?? 0,
      entries: rawEntries
          .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      callerEntry:
          callerJson != null ? LeaderboardEntry.fromJson(callerJson) : null,
      isOfflineFallback: isOfflineFallback,
    );
  }
}

class LeaderboardService {
  static Uri _buildUri(String path, [Map<String, String>? query]) {
    final base = PrefsService.leaderboardApiUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base$path');
    return query != null ? uri.replace(queryParameters: query) : uri;
  }

  static Future<bool> syncProfile({http.Client? client}) async {
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final streak = SadhanaService.getStreakCount();
      final payload = {
        'deviceId': PrefsService.deviceId,
        'displayName': PrefsService.userName,
        'avatarIndex': PrefsService.userAvatarIndex,
        'region': PrefsService.region,
        'streak': streak,
        'totalMalas': PrefsService.totalMalas,
        'totalPunya': PrefsService.punyaPoints,
        'dailyPunya': PrefsService.getDailyPunyaPoints(),
      };

      final res = await httpClient
          .post(
            _buildUri('/v1/sync'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        await PrefsService.setLeaderboardPendingSync(false);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Leaderboard sync deferred (offline): $e');
      return false;
    } finally {
      if (ownsClient) httpClient.close();
    }
  }

  static Future<LeaderboardSnapshot> fetchLeaderboard({
    String period = 'daily',
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    final deviceId = PrefsService.deviceId;

    try {
      if (PrefsService.leaderboardPendingSync) {
        await syncProfile(client: httpClient);
      }

      final uri = _buildUri('/v1/leaderboard', {
        'period': period,
        'deviceId': deviceId,
        'limit': '50',
      });

      final res = await httpClient.get(uri).timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        if (decoded['ok'] == true) {
          await PrefsService.setCachedLeaderboard(period, res.body);
          return LeaderboardSnapshot.fromJson(decoded);
        }
      }
    } catch (e) {
      debugPrint('Leaderboard fetch fallback to cache: $e');
    } finally {
      if (ownsClient) httpClient.close();
    }

    // Fallback 1: cached snapshot from last successful fetch
    final cachedRaw = PrefsService.getCachedLeaderboard(period);
    if (cachedRaw != null && cachedRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedRaw) as Map<String, dynamic>;
        return LeaderboardSnapshot.fromJson(decoded, isOfflineFallback: true);
      } catch (_) {}
    }

    // Fallback 2: local solo standing preview until live backend reachable
    final streak = SadhanaService.getStreakCount();
    final badge = SadhanaService.getCurrentMilestoneBadge(streak: streak);
    final localScore = period == 'all_time'
        ? PrefsService.punyaPoints
        : PrefsService.getDailyPunyaPoints();
    final solo = LeaderboardEntry(
      rank: 1,
      deviceId: deviceId,
      displayName: PrefsService.userName,
      avatarIndex: PrefsService.userAvatarIndex,
      region: PrefsService.region,
      rankTitle: badge.title,
      streak: streak,
      totalMalas: PrefsService.totalMalas,
      score: localScore,
      isCurrentUser: true,
    );

    return LeaderboardSnapshot(
      period: period,
      istDate: '',
      totalParticipants: 1,
      entries: [solo],
      callerEntry: solo,
      isOfflineFallback: true,
    );
  }
}
