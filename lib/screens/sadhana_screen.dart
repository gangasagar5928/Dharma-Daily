import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/bookmark_export_service.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../models/models.dart';
import '../services/leaderboard_service.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';
import 'bookmarks_screen.dart';
import 'detail_sheets.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';
import 'share_wisdom_screen.dart';
import 'updates_screen.dart';

class SadhanaScreen extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;

  const SadhanaScreen({super.key, required this.onThemeChanged});

  @override
  State<SadhanaScreen> createState() => _SadhanaScreenState();
}

class _SadhanaScreenState extends State<SadhanaScreen> {
  Future<void> _tapBead() async {
    final before = PrefsService.currentMalaBeads;
    if (before + 1 >= SadhanaService.malaSize) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    final res = await SadhanaService.incrementMalaBead();
    if (!mounted) return;
    setState(() {});
    if (res.completedMala) {
      LeaderboardService.syncProfile();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '108 Mala Completed! Total Malas: ${res.totalMalas} (+54 Punya)',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ds = DataService();
    final palette = AppTheme.glassPalette(context);
    final mantras = ds.japaMantras;
    final selectedId = PrefsService.selectedMantraId;
    final activeMantra = mantras.isNotEmpty
        ? mantras.firstWhere(
            (m) => m.id == selectedId,
            orElse: () => mantras.first,
          )
        : JapaMantra(
            id: 'om_namah_shivaya',
            title: 'Panchakshari Mantra',
            sanskrit: 'ॐ नमः शिवाय',
            transliteration: 'Om Namaḥ Śivāya',
            deity: 'Lord Shiva',
            meaning: 'I bow to the auspicious Reality within.',
            recommendedCount: 108,
          );

    final currentBeads = PrefsService.currentMalaBeads;
    final totalMalas = PrefsService.totalMalas;
    final streak = SadhanaService.getStreakCount();
    final badge = SadhanaService.getCurrentMilestoneBadge(streak: streak);
    final themeIndex = PrefsService.themeModeIndex;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('SADHANA & JAPA MALA'),
        actions: [
          IconButton(
            icon: Icon(Icons.person_outline_rounded, color: palette.accentGold),
            tooltip: 'Profile & Interests',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreen(
                  onThemeChanged: widget.onThemeChanged,
                ),
              ),
            ).then((_) => setState(() {})),
          ),
          IconButton(
            icon: Icon(Icons.notifications_active_outlined,
                color: palette.accentGold),
            tooltip: '5-6h Verse Pulse Settings',
            onPressed: () => showNotificationSheet(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Interactive 108-Bead Mala Card
            GlassCard(
              tintColor: palette.accentSaffron,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GlassPill(
                        label: '$totalMalas Malas Done',
                        icon: Icons.spa_rounded,
                        accentColor: palette.accentGold,
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          await SadhanaService.resetCurrentMala();
                          setState(() {});
                        },
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activeMantra.sanskrit,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.notoSansDevanagari(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${activeMantra.transliteration} • ${activeMantra.deity}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: _tapBead,
                    child: SizedBox(
                      width: 190,
                      height: 190,
                      child: CustomPaint(
                        painter: _MalaRingPainter(
                          beads: currentBeads,
                          total: SadhanaService.malaSize,
                          palette: palette,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$currentBeads',
                                key: const Key('mala_bead_count'),
                                style: GoogleFonts.cinzel(
                                  fontSize: 44,
                                  fontWeight: FontWeight.bold,
                                  color: palette.accentGold,
                                ),
                              ),
                              Text(
                                '/ 108 BEADS',
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Tap to Chant',
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: palette.accentSaffron,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (mantras.isNotEmpty)
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: mantras.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final m = mantras[index];
                          final active = m.id == activeMantra.id;
                          return ChoiceChip(
                            label: Text(
                              m.title,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: active,
                            selectedColor:
                                palette.accentSaffron.withValues(alpha: 0.35),
                            onSelected: (v) async {
                              if (!v) return;
                              await PrefsService.setSelectedMantraId(m.id);
                              setState(() {});
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Milestones & Verse Pulse Retention Hooks
            GlassCard(
              tintColor: palette.accentGold,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dharma Progress & Milestones',
                    style: GoogleFonts.cinzel(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _statTile(
                          palette,
                          'Streak',
                          '$streak Days',
                          Icons.local_fire_department_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statTile(
                          palette,
                          'Punya XP',
                          '${PrefsService.punyaPoints}',
                          Icons.auto_awesome,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LeaderboardScreen(),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: _statTile(
                            palette,
                            'Rank (Board →)',
                            badge.title,
                            Icons.leaderboard_rounded,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.notifications_active_outlined,
                      color: palette.accentGold,
                    ),
                    title: Text(
                      'Verse Pulse: Every ${PrefsService.versePulseIntervalHours} hours',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      badge.subtitle,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: () => showNotificationSheet(context),
                      child: const Text('Configure'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Appearance & Export Settings
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Frost Glass Theme & Saved Data',
                    style: GoogleFonts.cinzel(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Dark Celestial Glass'),
                        selected: themeIndex == 1,
                        onSelected: (_) {
                          widget.onThemeChanged(ThemeMode.dark);
                          setState(() {});
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Light Pearl Glass'),
                        selected: themeIndex == 2,
                        onSelected: (_) {
                          widget.onThemeChanged(ThemeMode.light);
                          setState(() {});
                        },
                      ),
                      ChoiceChip(
                        label: const Text('System'),
                        selected: themeIndex == 0,
                        onSelected: (_) {
                          widget.onThemeChanged(ThemeMode.system);
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${PrefsService.bookmarkedVerses.length} Saved Verses • ${PrefsService.favoriteTraditions.length} Rituals',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          final exported = BookmarkExportService.exportToJson(
                            verses: PrefsService.bookmarkedVerses,
                            traditions: PrefsService.favoriteTraditions,
                            userRegion: PrefsService.region,
                          );
                          Clipboard.setData(ClipboardData(text: exported));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Saved verses JSON copied to clipboard!',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_all_rounded, size: 18),
                        label: const Text('Export JSON'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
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
                      GlassPill(
                        label: 'Saved Sanctuary',
                        icon: Icons.bookmarks_outlined,
                        accentColor: palette.accentGold,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BookmarksScreen(),
                          ),
                        ).then((_) => setState(() {})),
                      ),
                      GlassPill(
                        label: 'Share Wisdom Card',
                        icon: Icons.share_outlined,
                        accentColor: palette.auspiciousGreen,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ShareWisdomScreen(),
                          ),
                        ),
                      ),
                      GlassPill(
                        label: 'Profile & Emblem',
                        icon: Icons.person_outline_rounded,
                        accentColor: palette.accentSaffron,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProfileScreen(
                              onThemeChanged: widget.onThemeChanged,
                            ),
                          ),
                        ).then((_) => setState(() {})),
                      ),
                      GlassPill(
                        label: "What's New",
                        icon: Icons.new_releases_outlined,
                        accentColor: palette.accentGold,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const UpdatesScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(
    GlassPalette palette,
    String label,
    String val,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: palette.glassFillStart,
        border: Border.all(color: palette.glassBorder),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: palette.accentGold),
          const SizedBox(height: 4),
          Text(
            val,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: palette.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 11,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MalaRingPainter extends CustomPainter {
  final int beads;
  final int total;
  final GlassPalette palette;

  _MalaRingPainter({
    required this.beads,
    required this.total,
    required this.palette,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    final trackPaint = Paint()
      ..color = palette.glassBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, trackPaint);

    final sweep = (beads / total).clamp(0.0, 1.0) * math.pi * 2;
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [
          palette.accentSaffron,
          palette.accentGold,
          palette.accentSaffron
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      progressPaint,
    );

    // Subtle 27-bead quadrant dots
    final dotPaint = Paint()
      ..color = palette.accentGold.withValues(alpha: 0.45);
    for (int i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + (i / 12) * math.pi * 2;
      final pt = Offset(
        center.dx + (radius - 14) * math.cos(angle),
        center.dy + (radius - 14) * math.sin(angle),
      );
      canvas.drawCircle(pt, 2.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MalaRingPainter oldDelegate) =>
      oldDelegate.beads != beads || oldDelegate.palette != palette;
}
