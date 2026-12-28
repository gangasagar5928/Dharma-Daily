import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';

/// Release Highlights & Feature Changelog screen.
class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    final notes = [
      (
        'Zero-Flicker Frost Glass Engine',
        'Static RepaintBoundary aurora mesh + GPU-safe frosted surfaces eliminate scroll color shimmer.',
        Icons.auto_awesome,
      ),
      (
        '4-Step Spiritual Onboarding & Profile',
        'Customize your sacred emblem, spiritual interests, region, and Verse Pulse rhythm.',
        Icons.person_outline_rounded,
      ),
      (
        'Month Grid Calendar & Day Timeline',
        'Full-month Vedic date grid with festival dots plus an hour-by-hour Choghadiya & Muhurta timeline.',
        Icons.view_timeline_outlined,
      ),
      (
        'Immersive Readers & Chant Timer',
        'Dedicated full-screen Scripture & Stotra readers with Devanagari search and 1–11m focus timer.',
        Icons.timer_outlined,
      ),
      (
        '5–6h Verse Pulse & 108 Japa Mala',
        'Configurable recurring shloka alerts, daily streaks, Punya XP, and haptic 108-bead Mala dial.',
        Icons.notifications_active_outlined,
      ),
    ];

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text("WHAT'S NEW")),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              tintColor: palette.auspiciousGreen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassPill(
                    label: 'v2.1 • Latest Release',
                    icon: Icons.rocket_launch_outlined,
                    accentColor: palette.auspiciousGreen,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'A New Update Just Dropped!',
                    style: GoogleFonts.cinzel(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Multi-screen Frost Glass experience, smoother scrolling, and richer Vedic tools.',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...notes.map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: palette.accentGold.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(n.$3, color: palette.accentGold),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.$1,
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              n.$2,
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                color: palette.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
