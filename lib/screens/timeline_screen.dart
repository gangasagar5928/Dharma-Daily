import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../models/abhijit_muhurta.dart';
import '../models/brahma_muhurta.dart';
import '../models/choghadiya.dart';
import '../models/panchang_engine.dart';
import '../models/rahu_kaal_helper.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';

class _TimelineBlock {
  final String time;
  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;
  final bool isLive;

  const _TimelineBlock({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
    this.isLive = false,
  });
}

/// Chronological Vedic Day Timeline inspired by structured planner flows.
class TimelineScreen extends StatelessWidget {
  final DateTime date;

  const TimelineScreen({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final region = PrefsService.region;
    final panchang = DataService().getPanchangOrCompute(date, region: region);
    final sunTimes = PanchangEngine.estimateSunriseSunset(date, region: region);
    final brahma = BrahmaMuhurtaCalculator.calculate(sunTimes.sunrise);
    final abhijit = AbhijitMuhurtaCalculator.calculate(
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
      weekday: date.weekday,
    );
    final rahu = RahuKaalHelper.calculate(
      date: date,
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
    );
    final choghadiyas = ChoghadiyaCalculator.calculateDayChoghadiya(
      date: date,
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
    );

    final now = DateTime.now();
    final isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;
    final hhmmNow =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final blocks = <_TimelineBlock>[
      _TimelineBlock(
        time: '${brahma['startTime']}',
        title: 'Brahma Muhurta • Sacred Dawn',
        subtitle:
            'Until ${brahma['endTime']} — peak clarity for meditation, study & mantra.',
        accent: palette.auspiciousGreen,
        icon: Icons.nights_stay_outlined,
        isLive: isToday &&
            hhmmNow.compareTo('${brahma['startTime']}') >= 0 &&
            hhmmNow.compareTo('${brahma['endTime']}') < 0,
      ),
      for (int i = 0; i < choghadiyas.length; i++)
        _TimelineBlock(
          time: choghadiyas[i].startTime,
          title:
              '${choghadiyas[i].name} Choghadiya (${choghadiyas[i].rulingPlanet})',
          subtitle: _buildChoghadiyaNote(
            choghadiyas[i],
            rahu,
            abhijit,
            i + 1,
          ),
          accent: choghadiyas[i].nature == ChoghadiyaNature.auspicious
              ? palette.auspiciousGreen
              : choghadiyas[i].nature == ChoghadiyaNature.neutral
                  ? palette.accentGold
                  : palette.alertCrimson,
          icon: choghadiyas[i].isAuspicious
              ? Icons.auto_awesome
              : Icons.schedule_rounded,
          isLive: isToday &&
              hhmmNow.compareTo(choghadiyas[i].startTime) >= 0 &&
              hhmmNow.compareTo(choghadiyas[i].endTime) < 0,
        ),
      _TimelineBlock(
        time:
            '${sunTimes.sunset.hour.toString().padLeft(2, '0')}:${sunTimes.sunset.minute.toString().padLeft(2, '0')}',
        title: 'Godhuli & Sandhya Aarti',
        subtitle:
            'Light an evening lamp, reflect on daily Dharma & protect streak.',
        accent: palette.accentSaffron,
        icon: Icons.local_fire_department_outlined,
      ),
    ];

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('DAY TIMELINE'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            GlassCard(
              tintColor: palette.accentGold,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE, d MMM yyyy').format(date),
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                        Text(
                          '${panchang.tithi} • ${panchang.nakshatra}',
                          style: GoogleFonts.cinzel(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: palette.accentGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GlassPill(
                    label: region,
                    accentColor: palette.accentSaffron,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(blocks.length, (i) {
              final b = blocks[i];
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 56,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                          b.time,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: b.isLive
                                ? palette.accentGold
                                : palette.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: b.accent,
                            boxShadow: b.isLive
                                ? [
                                    BoxShadow(
                                      color: b.accent.withValues(alpha: 0.7),
                                      blurRadius: 10,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        if (i < blocks.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: palette.glassBorder,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          tintColor: b.isLive ? b.accent : null,
                          borderColor: b.isLive
                              ? b.accent.withValues(alpha: 0.8)
                              : palette.glassBorder,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(b.icon, size: 16, color: b.accent),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      b.title,
                                      style: GoogleFonts.outfit(
                                        fontWeight: FontWeight.w700,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (b.isLive)
                                    GlassPill(
                                      label: 'NOW',
                                      accentColor: b.accent,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                b.subtitle,
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: palette.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _buildChoghadiyaNote(
    ChoghadiyaPeriod period,
    RahuKaalWindow rahu,
    Map<String, dynamic> abhijit,
    int slotIndex,
  ) {
    final notes = <String>['${period.startTime} – ${period.endTime}'];
    if (rahu.periodIndex == slotIndex) {
      notes.add('⚠️ Overlaps Rahu Kaal (${rahu.formattedRange})');
    }
    if (slotIndex == 4 || slotIndex == 5) {
      notes.add(
        'Midday Abhijit: ${abhijit['startTime']}–${abhijit['endTime']}',
      );
    }
    if (period.isGoodForTravel) {
      notes.add('Favorable for travel & new starts');
    }
    return notes.join(' • ');
  }
}
