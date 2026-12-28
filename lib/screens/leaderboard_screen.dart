import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/prefs_service.dart';
import '../services/leaderboard_service.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';
import 'onboarding_screen.dart';

/// Frost Glass Daily/Weekly/All-Time Sangha Leaderboard powered by Cloudflare D1.
class LeaderboardScreen extends StatefulWidget {
  final LeaderboardSnapshot? initialSnapshot;

  const LeaderboardScreen({super.key, this.initialSnapshot});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const List<String> _periods = ['daily', 'weekly', 'all_time'];

  final Map<String, LeaderboardSnapshot> _snapshots = {};
  bool _isLoading = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (widget.initialSnapshot != null) {
      _snapshots[widget.initialSnapshot!.period] = widget.initialSnapshot!;
      _isLoading = false;
    } else {
      _loadPeriod(_periods.first);
    }
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final period = _periods[_tabController.index];
        if (!_snapshots.containsKey(period)) {
          _loadPeriod(period);
        } else {
          setState(() {});
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPeriod(String period) async {
    setState(() => _isLoading = true);
    final snap = await LeaderboardService.fetchLeaderboard(period: period);
    if (!mounted) return;
    setState(() {
      _snapshots[period] = snap;
      _isLoading = false;
    });
  }

  Future<void> _syncNow() async {
    setState(() => _isSyncing = true);
    final ok = await LeaderboardService.syncProfile();
    final period = _periods[_tabController.index];
    final snap = await LeaderboardService.fetchLeaderboard(period: period);
    if (!mounted) return;
    setState(() {
      _snapshots[period] = snap;
      _isSyncing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Synced Punya & Streak to Sangha Leaderboard!'
              : 'Offline cache shown — sync queued automatically.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final activePeriod = _periods[_tabController.index];
    final snap = _snapshots[activePeriod];

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('SANGHA LEADERBOARD'),
          actions: [
            IconButton(
              icon: _isSyncing
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.accentGold,
                      ),
                    )
                  : Icon(Icons.sync_rounded, color: palette.accentGold),
              tooltip: 'Sync My Punya',
              onPressed: _isSyncing ? null : _syncNow,
            ),
            IconButton(
              icon: Icon(Icons.settings_ethernet, color: palette.textSecondary),
              tooltip: 'Backend Endpoint',
              onPressed: () => _showEndpointDialog(context, palette),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: palette.accentGold,
            labelColor: palette.accentGold,
            unselectedLabelColor: palette.textSecondary,
            labelStyle: GoogleFonts.cinzel(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            tabs: const [
              Tab(text: 'Daily (IST)'),
              Tab(text: 'Weekly'),
              Tab(text: 'All-Time'),
            ],
          ),
        ),
        body: _isLoading && snap == null
            ? Center(
                child: CircularProgressIndicator(color: palette.accentGold),
              )
            : _buildBoardBody(context, palette, snap),
      ),
    );
  }

  Widget _buildBoardBody(
    BuildContext context,
    GlassPalette palette,
    LeaderboardSnapshot? snap,
  ) {
    if (snap == null) {
      return const Center(child: Text('No leaderboard data yet.'));
    }

    final top3 = snap.entries.take(3).toList();
    final rest = snap.entries.length > 3
        ? snap.entries.sublist(3)
        : <LeaderboardEntry>[];
    final caller = snap.callerEntry;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _loadPeriod(snap.period),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                // Status & Daily Reset Banner
                GlassCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  tintColor: snap.isOfflineFallback
                      ? palette.accentSaffron
                      : palette.auspiciousGreen,
                  child: Row(
                    children: [
                      Icon(
                        snap.isOfflineFallback
                            ? Icons.cloud_queue_rounded
                            : Icons.cloud_done_outlined,
                        size: 18,
                        color: snap.isOfflineFallback
                            ? palette.accentSaffron
                            : palette.auspiciousGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          snap.isOfflineFallback
                              ? 'Showing local/cached standings — syncs automatically when backend is live.'
                              : '${snap.totalParticipants} seekers • Daily board resets 00:00 IST',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Top 3 Podium
                if (top3.isNotEmpty) _buildPodium(palette, top3),

                if (rest.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Community Standings',
                    style: GoogleFonts.cinzel(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...rest.map((e) => _buildRowTile(palette, e)),
                ],
              ],
            ),
          ),
        ),

        // Pinned Caller Standing Bar
        if (caller != null)
          SafeArea(
            top: false,
            child: GlassCard(
              useBlur: true,
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              tintColor: palette.accentGold,
              borderColor: palette.accentGold.withValues(alpha: 0.6),
              child: Row(
                children: [
                  GlassPill(
                    label: '#${caller.rank}',
                    accentColor: palette.accentGold,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    kDharmaEmblems[caller.avatarIndex % kDharmaEmblems.length]
                        .symbol,
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${caller.displayName} (You)',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          '${caller.rankTitle} • ${caller.streak}d streak • ${caller.totalMalas} Malas',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${caller.score} Punya',
                    style: GoogleFonts.cinzel(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: palette.accentGold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPodium(GlassPalette palette, List<LeaderboardEntry> top3) {
    final first = top3.isNotEmpty ? top3[0] : null;
    final second = top3.length > 1 ? top3[1] : null;
    final third = top3.length > 2 ? top3[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: second != null
              ? _podiumCard(
                  palette,
                  second,
                  medal: '🥈 #2',
                  accent: const Color(0xFFD1D5DB),
                  topPadding: 14,
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: first != null
              ? _podiumCard(
                  palette,
                  first,
                  medal: '👑 #1',
                  accent: palette.accentGold,
                  topPadding: 0,
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: third != null
              ? _podiumCard(
                  palette,
                  third,
                  medal: '🥉 #3',
                  accent: const Color(0xFFD97706),
                  topPadding: 20,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _podiumCard(
    GlassPalette palette,
    LeaderboardEntry entry, {
    required String medal,
    required Color accent,
    required double topPadding,
  }) {
    final emblem =
        kDharmaEmblems[entry.avatarIndex % kDharmaEmblems.length].symbol;
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: GlassCard(
        tintColor: accent,
        borderColor: entry.isCurrentUser
            ? palette.accentGold
            : accent.withValues(alpha: 0.45),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          children: [
            Text(
              medal,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
            const SizedBox(height: 6),
            Text(emblem, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              entry.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: palette.textPrimary,
              ),
            ),
            Text(
              '${entry.score} XP',
              style: GoogleFonts.cinzel(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
            Text(
              '🔥 ${entry.streak}d',
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowTile(GlassPalette palette, LeaderboardEntry entry) {
    final emblem =
        kDharmaEmblems[entry.avatarIndex % kDharmaEmblems.length].symbol;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        tintColor: entry.isCurrentUser ? palette.accentSaffron : null,
        borderColor:
            entry.isCurrentUser ? palette.accentGold : palette.glassBorder,
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text(
                '#${entry.rank}',
                style: GoogleFonts.cinzel(
                  fontWeight: FontWeight.bold,
                  color: entry.isCurrentUser
                      ? palette.accentGold
                      : palette.textSecondary,
                ),
              ),
            ),
            Text(emblem, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.isCurrentUser
                        ? '${entry.displayName} (You)'
                        : entry.displayName,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    '${entry.rankTitle} • ${entry.streak}d streak • ${entry.totalMalas} Malas',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${entry.score}',
              style: GoogleFonts.cinzel(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: palette.accentGold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEndpointDialog(
    BuildContext context,
    GlassPalette palette,
  ) async {
    final ctrl = TextEditingController(text: PrefsService.leaderboardApiUrl);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cloudflare Worker URL'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'https://dharma-daily-api.<subdomain>.workers.dev',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await PrefsService.setLeaderboardApiUrl(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              _loadPeriod(_periods[_tabController.index]);
            },
            child: const Text('Save & Sync'),
          ),
        ],
      ),
    );
  }
}
