import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../models/abhijit_muhurta.dart';
import '../models/brahma_muhurta.dart';
import '../models/choghadiya.dart';
import '../models/ekadashi_parana.dart';
import '../models/models.dart';
import '../models/nakshatra_pada.dart';
import '../models/panchang_engine.dart';
import '../models/rahu_kaal_helper.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDate;
  late String _selectedRegion;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedRegion = PrefsService.region;
    SadhanaService.recordActivity('panchang', punyaReward: 6);
  }

  @override
  Widget build(BuildContext context) {
    final ds = DataService();
    final palette = AppTheme.glassPalette(context);
    final panchang = ds.getPanchangOrCompute(
      _selectedDate,
      region: _selectedRegion,
    );
    final sunTimes = PanchangEngine.estimateSunriseSunset(
      _selectedDate,
      region: _selectedRegion,
    );
    final choghadiyaList = ChoghadiyaCalculator.calculateDayChoghadiya(
      date: _selectedDate,
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
    );
    final rahuWindow = RahuKaalHelper.calculate(
      date: _selectedDate,
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
    );
    final abhijit = AbhijitMuhurtaCalculator.calculate(
      sunrise: sunTimes.sunrise,
      sunset: sunTimes.sunset,
      weekday: _selectedDate.weekday,
    );
    final brahma = BrahmaMuhurtaCalculator.calculate(sunTimes.sunrise);
    final nakPada = NakshatraPada.calculate(panchang.moonLon);
    final isEkadashi = panchang.tithiName == 'Ekadashi';
    final nextSunrise = PanchangEngine.estimateSunriseSunset(
      _selectedDate.add(const Duration(days: 1)),
      region: _selectedRegion,
    ).sunrise;
    final paranaWindow = isEkadashi
        ? EkadashiParanaWindow(
            paranaStart: nextSunrise.add(const Duration(minutes: 5)),
            paranaEnd: nextSunrise.add(const Duration(hours: 2, minutes: 35)),
            fastingDayName: panchang.tithi,
          )
        : null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('PANCHANG & MUHURTA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today_rounded),
            tooltip: 'Jump to Today',
            onPressed: () => setState(() => _selectedDate = DateTime.now()),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.location_on_outlined),
            tooltip: 'Select Region',
            initialValue: _selectedRegion,
            onSelected: (val) async {
              await PrefsService.setRegion(val);
              setState(() => _selectedRegion = val);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'North India',
                child: Text('North India (Purnimanta)'),
              ),
              PopupMenuItem(
                value: 'South India',
                child: Text('South India (Amanta)'),
              ),
              PopupMenuItem(
                value: 'Gujarat & West',
                child: Text('Gujarat & Western India'),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 108),
        child: Column(
          children: [
            GlassCard(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
              child: CalendarDatePicker(
                initialDate: _selectedDate,
                firstDate: DateTime(2024, 1, 1),
                lastDate: DateTime(2035, 12, 31),
                onDateChanged: (date) => setState(() => _selectedDate = date),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  GlassPill(
                    label: _selectedRegion,
                    icon: Icons.place_outlined,
                    accentColor: palette.accentGold,
                  ),
                ],
              ),
            ),

            _FullPanchangGlassCard(
              panchang: panchang,
              nakPada: nakPada,
              sunTimes: sunTimes,
              brahma: brahma,
              abhijit: abhijit,
              rahuWindow: rahuWindow,
              isToday: _isSameDay(_selectedDate, DateTime.now()),
            ),

            if (paranaWindow != null)
              GlassCard(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                tintColor: palette.auspiciousGreen,
                child: Row(
                  children: [
                    Icon(Icons.spa, color: palette.auspiciousGreen),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${paranaWindow.fastingDayName} Fasting & Parana',
                            style: GoogleFonts.cinzel(
                              fontWeight: FontWeight.bold,
                              color: palette.auspiciousGreen,
                            ),
                          ),
                          Text(
                            'Next-day Dwadashi Parana window: ${paranaWindow.formattedRange}',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // 8-Period Daytime Choghadiya Timeline
            GlassCard(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Day Choghadiya Timeline',
                        style: GoogleFonts.cinzel(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      Text(
                        'Sunrise ${_fmt(sunTimes.sunrise)} • Sunset ${_fmt(sunTimes.sunset)}',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...choghadiyaList.map((period) {
                    final color = period.nature == ChoghadiyaNature.auspicious
                        ? palette.auspiciousGreen
                        : period.nature == ChoghadiyaNature.neutral
                            ? palette.accentGold
                            : palette.alertCrimson;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: color.withValues(alpha: 0.12),
                        border: Border.all(
                          color: color.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${period.name} (${period.rulingPlanet})',
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${period.startTime} - ${period.endTime}',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _FullPanchangGlassCard extends StatelessWidget {
  final PanchangDay panchang;
  final NakshatraPada nakPada;
  final SunriseSunsetTimes sunTimes;
  final Map<String, dynamic> brahma;
  final Map<String, dynamic> abhijit;
  final RahuKaalWindow rahuWindow;
  final bool isToday;

  const _FullPanchangGlassCard({
    required this.panchang,
    required this.nakPada,
    required this.sunTimes,
    required this.brahma,
    required this.abhijit,
    required this.rahuWindow,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final rahuLive = isToday && rahuWindow.isCurrentlyActive();
    final abhijitOk = (abhijit['isAuspicious'] as bool?) ?? true;

    return GlassCard(
      margin: const EdgeInsets.all(16),
      tintColor: palette.accentGold,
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
                      panchang.tithi,
                      style: GoogleFonts.cinzel(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: palette.accentGold,
                      ),
                    ),
                    Text(
                      '${panchang.paksha} Paksha • ${panchang.hinduMonth} Masa',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (rahuLive)
                GlassPill(
                  label: 'Rahu Kaal Active',
                  icon: Icons.warning_amber_rounded,
                  accentColor: palette.alertCrimson,
                ),
            ],
          ),
          if (panchang.special.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: panchang.special
                  .map(
                    (s) => GlassPill(
                      label: s,
                      icon: Icons.auto_awesome,
                      accentColor: palette.accentSaffron,
                    ),
                  )
                  .toList(),
            ),
          ],
          const Divider(height: 24),
          _row(
            palette,
            'Nakshatra & Pada',
            '${nakPada.nakshatraName} (Pada ${nakPada.pada})',
          ),
          _row(palette, 'Yoga', panchang.yoga),
          _row(palette, 'Karana', panchang.karan),
          _row(
            palette,
            'Brahma Muhurta',
            '${brahma['startTime']} - ${brahma['endTime']}',
            valueColor: palette.auspiciousGreen,
          ),
          _row(
            palette,
            'Abhijit Muhurta',
            abhijitOk
                ? '${abhijit['startTime']} - ${abhijit['endTime']}'
                : '${abhijit['startTime']} - ${abhijit['endTime']} (Wed Blocked)',
            valueColor:
                abhijitOk ? palette.auspiciousGreen : palette.alertCrimson,
          ),
          _row(
            palette,
            'Rahu Kaal',
            rahuWindow.formattedRange,
            valueColor: palette.alertCrimson,
          ),
          _row(
            palette,
            'Solar / Lunar Long.',
            'Sun ${panchang.sunLon.toStringAsFixed(1)}° • Moon ${panchang.moonLon.toStringAsFixed(1)}°',
          ),
        ],
      ),
    );
  }

  Widget _row(
    GlassPalette palette,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: palette.textSecondary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
