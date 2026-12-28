import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';

/// Shareable Dharma Wisdom & Invite Card screen.
class ShareWisdomScreen extends StatelessWidget {
  const ShareWisdomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = DataService();
    final palette = AppTheme.glassPalette(context);
    final verse = SadhanaService.getActivePulseVerse(pool: ds.allWisdomVerses);
    final streak = SadhanaService.getStreakCount();
    final badge = SadhanaService.getCurrentMilestoneBadge(streak: streak);

    final shareText =
        '॥ ${verse.sanskrit} ॥\n\n"${verse.translation}"\n\n— Shared from Dharma Daily (${PrefsService.userName} • $streak-day ${badge.title} streak)';

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('SHARE DHARMA CARD')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              GlassCard(
                tintColor: palette.accentSaffron,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DHARMA DAILY',
                          style: GoogleFonts.cinzel(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: palette.accentGold,
                          ),
                        ),
                        GlassPill(
                          label: '🔥 $streak Day Streak',
                          accentColor: palette.accentSaffron,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      verse.sanskrit,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.6,
                        color: palette.accentGold,
                      ),
                    ),
                    if (verse.transliteration.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        verse.transliteration,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                    const Divider(height: 24),
                    Text(
                      verse.translation,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        height: 1.5,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Shared by ${PrefsService.userName} • ${badge.title}',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: shareText));
                    SadhanaService.recordActivity('share', punyaReward: 10);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Wisdom card copied (+10 Punya)!'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy Formatted Shloka & Invite'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accentSaffron,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
