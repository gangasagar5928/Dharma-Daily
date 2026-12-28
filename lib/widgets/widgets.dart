import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/choghadiya.dart';
import '../models/models.dart';
import '../models/nakshatra_pada.dart';
import '../models/panchang_engine.dart';
import '../theme.dart';
import 'glass_components.dart';

class TopHeaderBanner extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onBackdropTap;
  final VoidCallback? onNotificationTap;
  final int streakCount;
  final String greeting;

  const TopHeaderBanner({
    super.key,
    this.onMenuTap,
    this.onSearchTap,
    this.onBackdropTap,
    this.onNotificationTap,
    this.streakCount = 0,
    this.greeting = '॥ धर्मो रक्षति रक्षितः ॥',
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    return GlassCard(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      borderRadius: 24,
      tintColor: palette.accentSaffron,
      child: Row(
        children: [
          InkWell(
            onTap: onMenuTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: palette.glassFillStart,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.glassBorder),
              ),
              child:
                  Icon(Icons.menu_rounded, color: palette.accentGold, size: 21),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DHARMA DAILY',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cinzel(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: palette.accentGold,
                  ),
                ),
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (streakCount > 0) ...[
            GlassPill(
              label: '${streakCount}d',
              icon: Icons.local_fire_department_rounded,
              accentColor: palette.accentSaffron,
            ),
            const SizedBox(width: 2),
          ],
          IconButton(
            onPressed: onBackdropTap,
            icon: Icon(Icons.wallpaper_rounded,
                size: 20, color: palette.accentGold),
            tooltip: 'Deity Backdrop',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: onSearchTap,
            icon: Icon(Icons.search_rounded,
                size: 21, color: palette.textPrimary),
            tooltip: 'Search Library',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: onNotificationTap,
            icon: Icon(
              Icons.notifications_active_outlined,
              size: 20,
              color: palette.accentGold,
            ),
            tooltip: 'Notifications',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onSeeAll;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cinzel(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: palette.accentGold,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: palette.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: Text(
                'Explore →',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600,
                  color: palette.accentSaffron,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SimplePanchangCard extends StatelessWidget {
  final PanchangDay panchang;
  final VoidCallback onTap;

  const SimplePanchangCard({
    super.key,
    required this.panchang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final now = DateTime.now();
    final sunTimes = PanchangEngine.estimateSunriseSunset(now);
    final periods = ChoghadiyaCalculator.calculateDayChoghadiya(
      date: now,
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
    );
    final activeChoghadiya = _pickActiveChoghadiya(periods, now);
    final pada =
        panchang.moonLon > 0 ? NakshatraPada.calculate(panchang.moonLon) : null;

    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      tintColor: palette.accentGold,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${panchang.weekday} • ${panchang.date}',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      panchang.tithi,
                      style: GoogleFonts.cinzel(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              GlassPill(
                label: '${panchang.hinduMonth} • ${panchang.paksha}',
                accentColor: palette.accentGold,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (activeChoghadiya != null)
                GlassPill(
                  label:
                      '${activeChoghadiya.name} (${activeChoghadiya.startTime}-${activeChoghadiya.endTime})',
                  icon: activeChoghadiya.isAuspicious
                      ? Icons.auto_awesome
                      : Icons.schedule,
                  accentColor: activeChoghadiya.isAuspicious
                      ? palette.auspiciousGreen
                      : palette.alertCrimson,
                ),
              GlassPill(
                label: pada != null
                    ? '${panchang.nakshatra} • Pada ${pada.pada}'
                    : panchang.nakshatra,
                icon: Icons.nights_stay_outlined,
                accentColor: palette.accentSaffron,
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              _metric(palette, 'Yoga', panchang.yoga),
              _metric(palette, 'Abhijit', panchang.abhijitMuhurta),
              _metric(palette, 'Rahu Kaal', panchang.rahuKaal, isAlert: true),
            ],
          ),
        ],
      ),
    );
  }

  ChoghadiyaPeriod? _pickActiveChoghadiya(
    List<ChoghadiyaPeriod> periods,
    DateTime now,
  ) {
    if (periods.isEmpty) return null;
    final hhmm =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    for (final p in periods) {
      if (hhmm.compareTo(p.startTime) >= 0 && hhmm.compareTo(p.endTime) < 0) {
        return p;
      }
    }
    return periods.first;
  }

  Widget _metric(
    GlassPalette palette,
    String label,
    String value, {
    bool isAlert = false,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 11,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isAlert ? palette.alertCrimson : palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class HeroTraditionCard extends StatelessWidget {
  final Tradition tradition;
  final VoidCallback onTap;

  const HeroTraditionCard({
    super.key,
    required this.tradition,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: palette.accentGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: palette.accentGold.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.auto_awesome,
                  color: palette.accentGold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tradition.title,
                      style: GoogleFonts.cinzel(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      tradition.subtitle,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: palette.accentGold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tradition.shortStory,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 14,
              height: 1.45,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              GlassPill(
                label: 'Scientific Logic Inside',
                icon: Icons.science_outlined,
                accentColor: palette.auspiciousGreen,
              ),
              const Spacer(),
              Text(
                'Read →',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.accentGold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FestivalCard extends StatelessWidget {
  final Festival festival;
  final VoidCallback onTap;

  const FestivalCard({super.key, required this.festival, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final dt = DateTime.tryParse(festival.date);
    final now = DateTime.now();
    final daysAway = dt != null
        ? DateTime(dt.year, dt.month, dt.day)
            .difference(DateTime(now.year, now.month, now.day))
            .inDays
        : null;
    final countdownLabel = daysAway == null
        ? festival.date
        : daysAway == 0
            ? 'Today'
            : daysAway > 0
                ? 'In ${daysAway}d'
                : festival.date;

    return SizedBox(
      width: 235,
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        tintColor: festival.color,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GlassPill(
                  label: countdownLabel,
                  accentColor: palette.accentGold,
                ),
                Text(
                  festival.date,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              festival.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cinzel(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              festival.significance,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 12,
                height: 1.35,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
