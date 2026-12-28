import 'dart:convert';
import 'package:dharma_daily/data/prefs_service.dart';
import 'package:dharma_daily/services/leaderboard_service.dart';
import 'package:dharma_daily/services/sadhana_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  group('LeaderboardService Cloud Sync & Fallback Tests', () {
    test('syncProfile sends device profile and clears pending flag on 200',
        () async {
      await PrefsService.setUserName('Meera');
      await SadhanaService.recordActivity('verse', punyaReward: 15);
      expect(PrefsService.leaderboardPendingSync, isTrue);

      Map<String, dynamic>? captured;
      final client = MockClient((req) async {
        expect(req.url.path, '/v1/sync');
        captured = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'ok': true, 'dailyRank': 1}), 200);
      });

      final synced = await LeaderboardService.syncProfile(client: client);
      expect(synced, isTrue);
      expect(PrefsService.leaderboardPendingSync, isFalse);
      expect(captured?['displayName'], 'Meera');
      expect(captured?['dailyPunya'], 15);
      expect(captured?['deviceId'], startsWith('dd-'));
    });

    test('fetchLeaderboard parses live ranks and falls back to cache offline',
        () async {
      final liveClient = MockClient((req) async {
        if (req.url.path == '/v1/sync') {
          return http.Response(jsonEncode({'ok': true}), 200);
        }
        return http.Response(
          jsonEncode({
            'ok': true,
            'period': 'daily',
            'istDate': '2026-12-28',
            'totalParticipants': 2,
            'entries': [
              {
                'rank': 1,
                'deviceId': 'dd-top1',
                'displayName': 'Raghav',
                'avatarIndex': 2,
                'region': 'North India',
                'rankTitle': 'Sadhaka',
                'streak': 25,
                'totalMalas': 12,
                'score': 180,
                'isCurrentUser': false,
              },
            ],
            'callerEntry': {
              'rank': 2,
              'deviceId': PrefsService.deviceId,
              'displayName': 'Seeker',
              'avatarIndex': 0,
              'region': 'North India',
              'rankTitle': 'Jijnasu',
              'streak': 1,
              'totalMalas': 0,
              'score': 20,
              'isCurrentUser': true,
            },
          }),
          200,
        );
      });

      final live = await LeaderboardService.fetchLeaderboard(
        period: 'daily',
        client: liveClient,
      );
      expect(live.isOfflineFallback, isFalse);
      expect(live.entries.first.displayName, 'Raghav');
      expect(live.callerEntry?.rank, 2);

      // Now simulate offline failure — should return cached snapshot cleanly
      final offlineClient = MockClient((_) async => throw Exception('offline'));
      final cached = await LeaderboardService.fetchLeaderboard(
        period: 'daily',
        client: offlineClient,
      );
      expect(cached.isOfflineFallback, isTrue);
      expect(cached.entries.first.displayName, 'Raghav');
    });
  });
}
