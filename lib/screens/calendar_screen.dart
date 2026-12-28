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
import 'detail_sheets.dart';
import 'timeline_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _visibleMonth;
  late String _selectedRegion;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _visibleMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    _selectedRegion = PrefsService.region;
    SadhanaService.recordActivity('panchang', punyaReward: 6);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + delta,
        1,
      );
    });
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

    final selectedKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final dayFestivals =
        ds.festivals.where((f) => f.date == selectedKey).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('PANCHANG & MUHURTA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.view_timeline_outlined),
            tooltip: 'Day Timeline',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TimelineScreen(date: _selectedDate),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.today_rounded),
            tooltip: 'Jump to Today',
            onPressed: () {
              final now = DateTime.now();
              setState(() {
                _selectedDate = now;
                _visibleMonth = DateTime(now.year, now.month, 1);
              });
            },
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
            // Custom Month Grid Calendar (matches visual planner aesthetic)
            GlassCard(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              padding: const EdgeInsets.all(14),
              child: _buildMonthGrid(context, palette, ds),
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
                    label: 'Day Timeline →',
                    icon: Icons.view_timeline_outlined,
                    accentColor: palette.accentSaffron,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TimelineScreen(date: _selectedDate),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            if (dayFestivals.isNotEmpty)
              ...dayFestivals.map(
                (f) => GlassCard(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 2),
                  tintColor: f.color,
                  onTap: () => showFestivalSheet(context, f),
                  child: Row(
                    children: [
                      Icon(Icons.celebration_rounded,
                          color: palette.accentGold),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.name,
                              style: GoogleFonts.cinzel(
                                fontWeight: FontWeight.bold,
                                color: palette.accentGold,
                              ),
                            ),
                            Text(
                              f.significance,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: palette.accentGold),
                    ],
                  ),
                ),
              ),

            _FullPanchangGlassCard(
              panchang: panchang,
              nakPada: nakPada,
              sunTimes: sunTimes,
              brahma: brahma,
              abhijit: abhijit,
              rahuWindow: rahuWindow,
              region: _selectedRegion,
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

  Widget _buildMonthGrid(
    BuildContext context,
    GlassPalette palette,
    DataService ds,
  ) {
    final daysInMonth = DateUtils.getDaysInMonth(
      _visibleMonth.year,
      _visibleMonth.month,
    );
    final firstWeekdayOffset = (_visibleMonth.weekday - 1) % 7;
    final festivalDates = ds.festivals.map((f) => f.date).toSet();
    final today = DateTime.now();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(Icons.chevron_left, color: palette.accentGold),
              onPressed: () => _shiftMonth(-1),
            ),
            Text(
              DateFormat('MMMM yyyy').format(_visibleMonth),
              style: GoogleFonts.cinzel(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: palette.accentGold,
              ),
            ),
            IconButton(
              icon: Icon(Icons.chevron_right, color: palette.accentGold),
              onPressed: () => _shiftMonth(1),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
              .map(
                (w) => Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: firstWeekdayOffset + daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 4,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, idx) {
            if (idx < firstWeekdayOffset) return const SizedBox.shrink();
            final dayNum = idx - firstWeekdayOffset + 1;
            final dt =
                DateTime(_visibleMonth.year, _visibleMonth.month, dayNum);
            final key = DateFormat('yyyy-MM-dd').format(dt);
            final isSelected = _isSameDay(dt, _selectedDate);
            final isToday = _isSameDay(dt, today);
            final hasFest = festivalDates.contains(key);

            return InkWell(
              onTap: () => setState(() => _selectedDate = dt),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isSelected
                      ? palette.accentSaffron.withValues(alpha: 0.38)
                      : isToday
                          ? palette.accentGold.withValues(alpha: 0.14)
                          : Colors.transparent,
                  border: isSelected
                      ? Border.all(color: palette.accentGold, width: 1.3)
                      : isToday
                          ? Border.all(
                              color: palette.accentGold.withValues(alpha: 0.4),
                            )
                          : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$dayNum',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: isSelected || isToday
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isSelected
                            ? palette.textPrimary
                            : palette.textPrimary,
                      ),
                    ),
                    if (hasFest)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.accentGold,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.accentGold,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'Festival / Sacred Observance',
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ],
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
  final String region;
  final bool isToday;

  const _FullPanchangGlassCard({
    required this.panchang,
    required this.nakPada,
    required this.sunTimes,
    required this.brahma,
    required this.abhijit,
    required this.rahuWindow,
    required this.region,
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
                      '${panchang.paksha} Paksha • ${panchang.hinduMonth} Masa • $region',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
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
