import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/data_service.dart';
import '../data/deity_backdrops.dart';
import '../data/prefs_service.dart';
import '../services/leaderboard_service.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/backdrop_picker_sheet.dart';
import '../widgets/glass_components.dart';
import '../widgets/widgets.dart';
import 'bookmarks_screen.dart';
import 'detail_sheets.dart';
import 'leaderboard_screen.dart';
import 'onboarding_screen.dart';
import 'profile_screen.dart';
import 'share_wisdom_screen.dart';
import 'timeline_screen.dart';
import 'updates_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int) onNavigateTab;
  final ValueChanged<ThemeMode> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.onNavigateTab,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _pulseTimer;

  @override
  void initState() {
    super.initState();
    _pulseTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    super.dispose();
  }

  String _timeGreeting() {
    final name = PrefsService.userName;
    final h = DateTime.now().hour;
    if (h < 12) return 'Suprabhatam, $name';
    if (h < 17) return 'Midday Dharma, $name';
    return 'Shubh Sandhya, $name';
  }

  String _formatCountdown(Duration rem) {
    if (rem <= Duration.zero) return 'Verse Pulse Ready ✨';
    final h = rem.inHours;
    final m = rem.inMinutes.remainder(60);
    return 'Next Verse Pulse in ${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final ds = DataService();
    final palette = AppTheme.glassPalette(context);
    final now = DateTime.now();
    final todayPanchang = ds.getPanchangOrCompute(
      now,
      region: PrefsService.region,
    );
    final versePool = ds.allWisdomVerses;
    final pulseVerse = SadhanaService.getActivePulseVerse(pool: versePool);
    final upcomingFestivals = ds.getUpcomingFestivals(limit: 8);
    final featuredTradition = ds.traditions.isNotEmpty
        ? ds.traditions[now.day % ds.traditions.length]
        : null;

    final streak = SadhanaService.getStreakCount(now: now);
    final badge = SadhanaService.getCurrentMilestoneBadge(streak: streak);
    final doneTasks = SadhanaService.getTodayCompletedTasks(now: now);
    final remaining = SadhanaService.getNextVersePulseRemaining(now: now);
    final intervalHrs = PrefsService.versePulseIntervalHours;
    final pulseKey =
        'pulse_${pulseVerse.number}_${pulseVerse.sanskrit.hashCode}';
    final isBookmarked = PrefsService.isBookmarked(pulseKey);
    final emblem =
        kDharmaEmblems[PrefsService.userAvatarIndex % kDharmaEmblems.length];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 108),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TopHeaderBanner(
                streakCount: streak,
                greeting: '${emblem.symbol} ${_timeGreeting()}',
                onMenuTap: () => Scaffold.of(context).openDrawer(),
                onBackdropTap: () => showBackdropPickerSheet(context),
                onSearchTap: () => widget.onNavigateTab(2),
                onNotificationTap: () => showNotificationSheet(context),
              ),

              // Quick Multi-Screen Navigation Rail
              SizedBox(
                height: 54,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  children: [
                    GlassPill(
                      label: 'Deity Photo',
                      icon: Icons.wallpaper_rounded,
                      accentColor: palette.accentSaffron,
                      onTap: () => showBackdropPickerSheet(context),
                    ),
                    const SizedBox(width: 8),
                    GlassPill(
                      label: 'Leaderboard',
                      icon: Icons.leaderboard_rounded,
                      accentColor: palette.accentGold,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LeaderboardScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GlassPill(
                      label: 'Day Timeline',
                      icon: Icons.view_timeline_outlined,
                      accentColor: palette.accentGold,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TimelineScreen(date: now),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GlassPill(
                      label: 'Saved (${PrefsService.bookmarkedVerses.length})',
                      icon: Icons.bookmark_outline_rounded,
                      accentColor: palette.accentSaffron,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookmarksScreen(),
                        ),
                      ).then((_) => setState(() {})),
                    ),
                    const SizedBox(width: 8),
                    GlassPill(
                      label: 'Share Card',
                      icon: Icons.share_outlined,
                      accentColor: palette.auspiciousGreen,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ShareWisdomScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GlassPill(
                      label: 'Profile',
                      icon: Icons.person_outline_rounded,
                      accentColor: palette.accentGold,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(
                            onThemeChanged: widget.onThemeChanged,
                          ),
                        ),
                      ).then((_) => setState(() {})),
                    ),
                    const SizedBox(width: 8),
                    GlassPill(
                      label: "What's New",
                      icon: Icons.new_releases_outlined,
                      accentColor: palette.accentSaffron,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UpdatesScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // Live Ishta Darshan & Quick Pranam Card
              _buildDarshanCard(palette, now),

              // Daily Sadhana Retention & Streak Strip
              GlassCard(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                tintColor: palette.accentSaffron,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GlassPill(
                          label: '$streak Day Streak',
                          icon: Icons.local_fire_department_rounded,
                          accentColor: palette.accentSaffron,
                        ),
                        const SizedBox(width: 8),
                        GlassPill(
                          label:
                              '${badge.title} • ${PrefsService.punyaPoints} Punya',
                          icon: Icons.leaderboard_rounded,
                          accentColor: palette.accentGold,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LeaderboardScreen(),
                            ),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => widget.onNavigateTab(3),
                          child: Text(
                            'Mala →',
                            style: GoogleFonts.outfit(
                              color: palette.accentGold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (doneTasks.length / 3).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor:
                            palette.glassBorder.withValues(alpha: 0.35),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          doneTasks.length >= 3
                              ? palette.auspiciousGreen
                              : palette.accentGold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      doneTasks.length >= 3
                          ? 'All 3 daily Sadhana rituals completed today ✨'
                          : '${doneTasks.length}/3 daily Sadhana complete • Tap any orb below',
                      style: GoogleFonts.outfit(
                        fontSize: 11.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _sadhanaOrb(
                          palette,
                          label: 'Daily Shloka',
                          done: doneTasks.contains('verse'),
                          icon: Icons.menu_book_rounded,
                          onTap: () async {
                            await SadhanaService.recordActivity('verse');
                            setState(() {});
                          },
                        ),
                        const SizedBox(width: 8),
                        _sadhanaOrb(
                          palette,
                          label: 'Panchang',
                          done: doneTasks.contains('panchang'),
                          icon: Icons.wb_sunny_outlined,
                          onTap: () async {
                            await SadhanaService.recordActivity('panchang');
                            setState(() {});
                            widget.onNavigateTab(1);
                          },
                        ),
                        const SizedBox(width: 8),
                        _sadhanaOrb(
                          palette,
                          label: 'Japa Mala',
                          done: doneTasks.contains('mala') ||
                              doneTasks.contains('mala_quarter'),
                          icon: Icons.spa_outlined,
                          onTap: () => widget.onNavigateTab(3),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Today's Celestial Panchang
              SectionHeader(
                title: "Today's Panchang",
                subtitle: 'Live Choghadiya, Tithi & Muhurta',
                onSeeAll: () => widget.onNavigateTab(1),
              ),
              SimplePanchangCard(
                panchang: todayPanchang,
                onTap: () async {
                  await SadhanaService.recordActivity('panchang');
                  if (mounted) {
                    setState(() {});
                    widget.onNavigateTab(1);
                  }
                },
              ),

              // 5-6 Hour Verse Time Pulse Card
              SectionHeader(
                title: 'Verse Time Pulse',
                subtitle: 'Refreshes every ${intervalHrs}h with reminder',
                onSeeAll: () => showNotificationSheet(context),
              ),
              GlassCard(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                tintColor: palette.accentGold,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GlassPill(
                          label: _formatCountdown(remaining),
                          icon: Icons.hourglass_bottom_rounded,
                          accentColor: remaining <= Duration.zero
                              ? palette.auspiciousGreen
                              : palette.accentGold,
                        ),
                        const Spacer(),
                        IconButton(
                          icon: Icon(
                            Icons.share_outlined,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ShareWisdomScreen(),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(
                                text:
                                    '${pulseVerse.sanskrit}\n\n${pulseVerse.translation}',
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Verse copied to clipboard'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isBookmarked
                                ? palette.accentGold
                                : palette.textSecondary,
                          ),
                          onPressed: () async {
                            await PrefsService.toggleBookmark(pulseKey);
                            await SadhanaService.recordActivity(
                              'bookmark',
                              punyaReward: 5,
                            );
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SelectableText(
                      pulseVerse.sanskrit,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.55,
                        color: palette.accentGold,
                      ),
                    ),
                    if (pulseVerse.transliteration.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        pulseVerse.transliteration,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      pulseVerse.translation,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        height: 1.45,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () async {
                              HapticFeedback.lightImpact();
                              await SadhanaService.drawNextVerse(
                                poolLength: versePool.length,
                                intervalHours: intervalHrs,
                              );
                              if (mounted) setState(() {});
                            },
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: const Text('Draw Next Shloka (+10 Punya)'),
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.accentSaffron,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (upcomingFestivals.isNotEmpty) ...[
                const SectionHeader(
                  title: 'Upcoming Festivals',
                  subtitle: 'Sacred celebrations & vrats',
                ),
                SizedBox(
                  height: 162,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: upcomingFestivals.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final f = upcomingFestivals[index];
                      return FestivalCard(
                        festival: f,
                        onTap: () => showFestivalSheet(context, f),
                      );
                    },
                  ),
                ),
              ],

              if (featuredTradition != null) ...[
                SectionHeader(
                  title: 'Ritual & Science',
                  subtitle: 'Ancient practice decoded',
                  onSeeAll: () => widget.onNavigateTab(2),
                ),
                HeroTraditionCard(
                  tradition: featuredTradition,
                  onTap: () => showTraditionSheet(context, featuredTradition),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDarshanCard(GlassPalette palette, DateTime now) {
    return ValueListenableBuilder<String>(
      valueListenable: PrefsService.backdropNotifier,
      builder: (context, backdropId, _) {
        final active = SacredBackdrops.resolve(backdropId, now: now);
        final darshanCount = PrefsService.getDarshanCountToday(now: now);
        final isAuto = backdropId == SacredBackdrops.dailyId;

        return GlassCard(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          tintColor: active.accentColor,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => showBackdropPickerSheet(context),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active.accentColor.withValues(alpha: 0.85),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: active.accentColor.withValues(alpha: 0.30),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: active.assetPath != null
                        ? Image.asset(
                            active.assetPath!,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.35),
                            errorBuilder: (_, __, ___) =>
                                Icon(active.icon, color: active.accentColor),
                          )
                        : Container(
                            color: active.accentColor.withValues(alpha: 0.20),
                            child: Icon(active.icon, color: active.accentColor),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isAuto
                                ? 'Today’s Darshan • ${active.name}'
                                : '${active.name} Darshan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cinzel(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: palette.accentGold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      active.mantra,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      darshanCount == 0
                          ? 'Tap Offer Pranam for a daily blessing'
                          : '$darshanCount sacred Pranams offered today',
                      style: GoogleFonts.outfit(
                        fontSize: 11.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassPill(
                    label: 'Pranam +1',
                    icon: Icons.favorite_rounded,
                    accentColor: active.accentColor,
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      final count =
                          await PrefsService.incrementDarshanCountToday();
                      await PrefsService.setPunyaPoints(
                        PrefsService.punyaPoints + 1,
                      );
                      await PrefsService.addDailyPunyaPoints(1);
                      await SadhanaService.recordActivity(
                        'darshan',
                        punyaReward: 0,
                      );
                      if (count % 5 == 0) {
                        LeaderboardService.syncProfile();
                      }
                      if (context.mounted) {
                        setState(() {});
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 2),
                              content: Text(
                                '${active.mantra} • Pranam #$count (+1 Punya)',
                              ),
                            ),
                          );
                      }
                    },
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => showBackdropPickerSheet(context),
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        'Change Deity',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.accentGold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sadhanaOrb(
    GlassPalette palette, {
    required String label,
    required bool done,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final color = done ? palette.auspiciousGreen : palette.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: (done ? palette.auspiciousGreen : palette.glassFillStart)
                .withValues(alpha: done ? 0.18 : 0.45),
            border: Border.all(
              color: done
                  ? palette.auspiciousGreen.withValues(alpha: 0.65)
                  : palette.glassBorder,
            ),
          ),
          child: Column(
            children: [
              Icon(
                done ? Icons.check_circle_rounded : icon,
                size: 18,
                color: color,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: done ? palette.textPrimary : palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
