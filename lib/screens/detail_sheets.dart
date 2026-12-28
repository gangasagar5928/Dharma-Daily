import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../models/devanagari_search.dart';
import '../models/models.dart';
import '../services/notification_service.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';
import 'drive_pdf_screen.dart';

void showScriptureSheet(BuildContext context, ScriptureItem scripture) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ScriptureDetailSheet(scripture: scripture),
  );
}

void showTraditionSheet(BuildContext context, Tradition tradition) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => TraditionDetailSheet(tradition: tradition),
  );
}

void showFestivalSheet(BuildContext context, Festival festival) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => FestivalDetailSheet(festival: festival),
  );
}

void showVedaSheet(BuildContext context, VedaText veda) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => VedaDetailSheet(veda: veda),
  );
}

void showPuranSheet(BuildContext context, PuranText puran) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => PuranDetailSheet(puran: puran),
  );
}

void showStotraSheet(BuildContext context, StotraText stotra) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => StotraDetailSheet(stotra: stotra),
  );
}

void showNotificationSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const NotificationDetailSheet(),
  );
}

class _GlassSheetShell extends StatelessWidget {
  final double heightFactor;
  final Widget child;

  const _GlassSheetShell({
    this.heightFactor = 0.88,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: RepaintBoundary(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            height: MediaQuery.of(context).size.height * heightFactor,
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(32)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.lensBase.withValues(
                    alpha: palette.isDark ? 0.88 : 0.92,
                  ),
                  palette.backgroundGradient.first.withValues(
                    alpha: palette.isDark ? 0.95 : 0.96,
                  ),
                ],
              ),
              border: Border(
                top: BorderSide(
                  color: palette.specularHighlight.withValues(alpha: 0.72),
                  width: 1.5,
                ),
              ),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 6),
                  width: 48,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: palette.specularHighlight.withValues(alpha: 0.50),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NotificationDetailSheet extends StatefulWidget {
  const NotificationDetailSheet({super.key});

  @override
  State<NotificationDetailSheet> createState() =>
      _NotificationDetailSheetState();
}

class _NotificationDetailSheetState extends State<NotificationDetailSheet> {
  late bool _versePulseAlert;
  late bool _panchangTithiAlert;
  late bool _eveningStreakAlert;
  late bool _festivalAlert;
  late int _intervalHours;

  @override
  void initState() {
    super.initState();
    _versePulseAlert = PrefsService.shlokaAlert;
    _panchangTithiAlert = PrefsService.panchangAlert;
    _eveningStreakAlert = PrefsService.eveningReminderAlert;
    _festivalAlert = PrefsService.festivalAlert;
    _intervalHours = PrefsService.versePulseIntervalHours;
  }

  Future<void> _reschedule() async {
    final ds = DataService();
    final todayPanchang = ds.getPanchangOrCompute(
      DateTime.now(),
      region: PrefsService.region,
    );
    await NotificationService.scheduleAllHooks(
      intervalHours: _intervalHours,
      versePulseEnabled: _versePulseAlert,
      panchangEnabled: _panchangTithiAlert,
      eveningSadhanaEnabled: _eveningStreakAlert,
      festivalEnabled: _festivalAlert,
      versePool: ds.allWisdomVerses,
      todayPanchang: todayPanchang,
      streakCount: SadhanaService.getStreakCount(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    return _GlassSheetShell(
      heightFactor: 0.84,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.notifications_active, color: palette.accentGold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Verse Pulse & Reminders',
                    style: GoogleFonts.cinzel(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GlassCard(
                  tintColor: palette.accentSaffron,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '✨ Verse Time Pulse (Every ${_intervalHours}h)',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: palette.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          'Gentle Gita & Upanishad reminder every $_intervalHours hours during waking hours (06:00–22:00).',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                        value: _versePulseAlert,
                        activeThumbColor: palette.accentGold,
                        onChanged: (val) async {
                          await PrefsService.setShlokaAlert(val);
                          setState(() => _versePulseAlert = val);
                          await _reschedule();
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pulse Cadence:',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [4, 5, 6, 8].map((hrs) {
                          final active = _intervalHours == hrs;
                          return ChoiceChip(
                            label: Text('Every ${hrs}h'),
                            selected: active,
                            selectedColor:
                                palette.accentSaffron.withValues(alpha: 0.35),
                            onSelected: (v) async {
                              if (!v) return;
                              await PrefsService.setVersePulseIntervalHours(
                                hrs,
                              );
                              setState(() => _intervalHours = hrs);
                              await _reschedule();
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  palette,
                  title: '🌅 Morning Panchang Brief (06:15)',
                  subtitle:
                      'Daily Tithi, Nakshatra, Abhijit Muhurta & Rahu Kaal warning',
                  value: _panchangTithiAlert,
                  onChanged: (val) async {
                    await PrefsService.setPanchangAlert(val);
                    setState(() => _panchangTithiAlert = val);
                    await _reschedule();
                  },
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  palette,
                  title: '🪔 Evening Streak Guard (19:30)',
                  subtitle:
                      'Protects your daily Sadhana streak with a quick Sandhya cue',
                  value: _eveningStreakAlert,
                  onChanged: (val) async {
                    await PrefsService.setEveningReminderAlert(val);
                    setState(() => _eveningStreakAlert = val);
                    await _reschedule();
                  },
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  palette,
                  title: '🚩 Vrat, Ekadashi & Festival Alerts',
                  subtitle: 'Morning observance reminder on sacred days',
                  value: _festivalAlert,
                  onChanged: (val) async {
                    await PrefsService.setFestivalAlert(val);
                    setState(() => _festivalAlert = val);
                    await _reschedule();
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () async {
                    final ds = DataService();
                    final verse = SadhanaService.getActivePulseVerse(
                      pool: ds.allWisdomVerses,
                    );
                    await NotificationService.sendInstantTestVersePulse(
                      verse: verse,
                      streakCount: SadhanaService.getStreakCount(),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Test Verse Pulse notification dispatched!',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('Send Test Verse Pulse Now'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accentSaffron,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleCard(
    GlassPalette palette, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          title,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: palette.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.outfit(fontSize: 12, color: palette.textSecondary),
        ),
        value: value,
        activeThumbColor: palette.accentGold,
        onChanged: onChanged,
      ),
    );
  }
}

class ScriptureDetailSheet extends StatefulWidget {
  final ScriptureItem scripture;
  const ScriptureDetailSheet({super.key, required this.scripture});

  @override
  State<ScriptureDetailSheet> createState() => _ScriptureDetailSheetState();
}

class _ScriptureDetailSheetState extends State<ScriptureDetailSheet> {
  late int _selectedChapterIndex;
  String _verseQuery = '';
  double _fontSize = PrefsService.readerFontSize;

  @override
  void initState() {
    super.initState();
    final savedCh = PrefsService.getLastReadChapter(widget.scripture.id);
    final idx =
        widget.scripture.chapters.indexWhere((c) => c.number == savedCh);
    _selectedChapterIndex = idx >= 0 ? idx : 0;
    SadhanaService.recordActivity('verse', punyaReward: 6);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final currentChapter = widget.scripture.chapters.isNotEmpty
        ? widget.scripture.chapters[_selectedChapterIndex]
        : null;

    final filteredVerses = (currentChapter?.verses ?? []).where((v) {
      if (_verseQuery.isEmpty) return true;
      final q = _verseQuery.toLowerCase();
      return DevanagariSearch.matches(v.sanskrit, _verseQuery) ||
          v.translation.toLowerCase().contains(q) ||
          v.transliteration.toLowerCase().contains(q) ||
          v.meaning.toLowerCase().contains(q);
    }).toList();

    return _GlassSheetShell(
      heightFactor: 0.92,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.scripture.title,
                        style: GoogleFonts.cinzel(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      Text(
                        widget.scripture.subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.text_decrease_rounded, size: 20),
                  tooltip: 'Decrease text size',
                  onPressed: () async {
                    final next = (_fontSize - 1.5).clamp(13.0, 26.0);
                    await PrefsService.setReaderFontSize(next);
                    setState(() => _fontSize = next);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.text_increase_rounded, size: 20),
                  tooltip: 'Increase text size',
                  onPressed: () async {
                    final next = (_fontSize + 1.5).clamp(13.0, 26.0);
                    await PrefsService.setReaderFontSize(next);
                    setState(() => _fontSize = next);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search Sanskrit or English verse in chapter...',
                prefixIcon: Icon(Icons.search, color: palette.accentGold),
                isDense: true,
                filled: true,
                fillColor: palette.glassFillStart,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: palette.glassBorder),
                ),
              ),
              onChanged: (v) => setState(() => _verseQuery = v),
            ),
          ),
          if (widget.scripture.chapters.length > 1)
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: widget.scripture.chapters.length,
                itemBuilder: (context, index) {
                  final isSelected = index == _selectedChapterIndex;
                  final ch = widget.scripture.chapters[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: ChoiceChip(
                      label: Text('Ch ${ch.number}: ${ch.name}'),
                      selected: isSelected,
                      selectedColor:
                          palette.accentSaffron.withValues(alpha: 0.35),
                      onSelected: (val) async {
                        if (!val) return;
                        setState(() => _selectedChapterIndex = index);
                        await PrefsService.saveReadingProgress(
                          scriptureId: widget.scripture.id,
                          chapter: ch.number,
                          verse: 1,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: currentChapter == null || filteredVerses.isEmpty
                ? const Center(child: Text('No matching verses found.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredVerses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final verse = filteredVerses[index];
                      final verseKey =
                          '${widget.scripture.id}_${currentChapter.number}_${verse.number}';
                      final isBookmarked = PrefsService.isBookmarked(verseKey);

                      return GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GlassPill(
                                  label:
                                      'Ch ${currentChapter.number} • Shloka ${verse.number}',
                                  accentColor: palette.accentGold,
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.copy_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                            text:
                                                '${verse.sanskrit}\n\n${verse.translation}',
                                          ),
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text('Verse copied'),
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
                                        await PrefsService.toggleBookmark(
                                          verseKey,
                                        );
                                        await PrefsService.saveReadingProgress(
                                          scriptureId: widget.scripture.id,
                                          chapter: currentChapter.number,
                                          verse: verse.number,
                                        );
                                        await SadhanaService.recordActivity(
                                          'bookmark',
                                          punyaReward: 5,
                                        );
                                        setState(() {});
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SelectableText(
                              verse.sanskrit,
                              style: GoogleFonts.notoSansDevanagari(
                                fontSize: _fontSize + 1,
                                fontWeight: FontWeight.bold,
                                height: 1.55,
                                color: palette.accentGold,
                              ),
                            ),
                            if (verse.transliteration.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              SelectableText(
                                verse.transliteration,
                                style: GoogleFonts.outfit(
                                  fontSize: _fontSize - 3,
                                  fontStyle: FontStyle.italic,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                            const Divider(height: 18),
                            SelectableText(
                              verse.translation,
                              style: GoogleFonts.outfit(
                                fontSize: _fontSize - 1.5,
                                height: 1.5,
                                color: palette.textPrimary,
                              ),
                            ),
                            if (verse.meaning.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              GlassCard(
                                borderRadius: 12,
                                blurSigma: 8,
                                tintColor: palette.accentSaffron,
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  'Insight: ${verse.meaning}',
                                  style: GoogleFonts.outfit(
                                    fontSize: _fontSize - 3,
                                    color: palette.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class StotraDetailSheet extends StatefulWidget {
  final StotraText stotra;
  const StotraDetailSheet({super.key, required this.stotra});

  @override
  State<StotraDetailSheet> createState() => _StotraDetailSheetState();
}

class _StotraDetailSheetState extends State<StotraDetailSheet> {
  double _fontSize = PrefsService.readerFontSize;

  @override
  void initState() {
    super.initState();
    SadhanaService.recordActivity('stotra', punyaReward: 10);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final st = widget.stotra;

    return _GlassSheetShell(
      heightFactor: 0.90,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        st.title,
                        style: GoogleFonts.cinzel(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      Text(
                        '${st.titleHi} • ${st.deity}',
                        style: GoogleFonts.notoSansDevanagari(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.text_decrease_rounded, size: 20),
                  onPressed: () => setState(
                    () => _fontSize = (_fontSize - 1.5).clamp(13.0, 26.0),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.text_increase_rounded, size: 20),
                  onPressed: () => setState(
                    () => _fontSize = (_fontSize + 1.5).clamp(13.0, 26.0),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GlassCard(
                  tintColor: palette.auspiciousGreen,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.spa_outlined, color: palette.auspiciousGreen),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          st.benefit,
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            height: 1.45,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...st.verses.map(
                  (v) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GlassPill(
                            label: '${st.category} • Verse ${v.number}',
                            accentColor: palette.accentGold,
                          ),
                          const SizedBox(height: 12),
                          SelectableText(
                            v.sanskrit,
                            style: GoogleFonts.notoSansDevanagari(
                              fontSize: _fontSize + 1,
                              fontWeight: FontWeight.bold,
                              height: 1.6,
                              color: palette.accentGold,
                            ),
                          ),
                          if (v.transliteration.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            SelectableText(
                              v.transliteration,
                              style: GoogleFonts.outfit(
                                fontSize: _fontSize - 3,
                                fontStyle: FontStyle.italic,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                          const Divider(height: 18),
                          SelectableText(
                            v.translation,
                            style: GoogleFonts.outfit(
                              fontSize: _fontSize - 1.5,
                              height: 1.5,
                              color: palette.textPrimary,
                            ),
                          ),
                          if (v.meaning.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              v.meaning,
                              style: GoogleFonts.outfit(
                                fontSize: _fontSize - 3,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TraditionDetailSheet extends StatefulWidget {
  final Tradition tradition;
  const TraditionDetailSheet({super.key, required this.tradition});

  @override
  State<TraditionDetailSheet> createState() => _TraditionDetailSheetState();
}

class _TraditionDetailSheetState extends State<TraditionDetailSheet> {
  bool _isHindi = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.tradition;
    final palette = AppTheme.glassPalette(context);
    final isFav = PrefsService.isFavoriteTradition(t.id);

    return _GlassSheetShell(
      heightFactor: 0.86,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isHindi ? t.titleHi : t.title,
                        style: GoogleFonts.cinzel(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      Text(
                        _isHindi ? t.subtitleHi : t.subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ChoiceChip(
                  label: Text(_isHindi ? 'हिन्दी' : 'English'),
                  selected: _isHindi,
                  onSelected: (v) => setState(() => _isHindi = v),
                ),
                IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? palette.alertCrimson : palette.textSecondary,
                  ),
                  onPressed: () async {
                    await PrefsService.toggleFavoriteTradition(t.id);
                    setState(() {});
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isHindi ? 'संक्षिप्त परिचय' : 'Overview & Meaning',
                          style: GoogleFonts.cinzel(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: palette.accentGold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isHindi ? t.shortStoryHi : t.shortStory,
                          style: GoogleFonts.outfit(fontSize: 15, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isHindi
                              ? 'ऐतिहासिक एवं शास्त्रीय मूल'
                              : 'Historical Origin',
                          style: GoogleFonts.cinzel(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: palette.accentGold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isHindi ? t.historicalOriginHi : t.historicalOrigin,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            height: 1.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    tintColor: palette.auspiciousGreen,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.science_outlined,
                              color: palette.auspiciousGreen,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isHindi
                                  ? 'आधुनिक वैज्ञानिक दृष्टिकोण'
                                  : 'Scientific Rationale',
                              style: GoogleFonts.cinzel(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: palette.auspiciousGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isHindi ? t.scientificLogicHi : t.scientificLogic,
                          style: GoogleFonts.outfit(fontSize: 14, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  if (t.source.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    GlassPill(
                      label: 'Source: ${t.source}',
                      icon: Icons.menu_book_outlined,
                      accentColor: palette.accentSaffron,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VedaDetailSheet extends StatefulWidget {
  final VedaText veda;
  const VedaDetailSheet({super.key, required this.veda});

  @override
  State<VedaDetailSheet> createState() => _VedaDetailSheetState();
}

class _VedaDetailSheetState extends State<VedaDetailSheet> {
  int _selectedSectionIndex = 0;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final v = widget.veda;
    final currentSection =
        v.sections.isNotEmpty ? v.sections[_selectedSectionIndex] : null;

    return _GlassSheetShell(
      heightFactor: 0.90,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.name,
                        style: GoogleFonts.notoSansDevanagari(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      Text(
                        v.subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon:
                      Icon(Icons.picture_as_pdf, color: palette.accentSaffron),
                  tooltip: 'Read Full PDF Scan (Google Drive)',
                  onPressed: () async {
                    await DriveSourcesService().load();
                    final sources = DriveSourcesService().vedas;
                    final source = sources.firstWhere(
                      (s) => s.id == v.id,
                      orElse: () => sources.first,
                    );
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DrivePdfScreen(source: source),
                        ),
                      );
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (v.sections.length > 1)
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: v.sections.length,
                itemBuilder: (context, index) {
                  final sec = v.sections[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: ChoiceChip(
                      label: Text(
                        sec.sectionName,
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: index == _selectedSectionIndex,
                      onSelected: (val) {
                        if (val) setState(() => _selectedSectionIndex = index);
                      },
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    tintColor: palette.accentSaffron,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            GlassPill(
                              label: '${v.totalMandalas} मण्डल / काण्ड',
                              accentColor: palette.accentGold,
                            ),
                            GlassPill(
                              label: '${v.totalSuktas} सूक्त / ऋचाएं',
                              accentColor: palette.accentSaffron,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          v.summary,
                          style: GoogleFonts.notoSansDevanagari(
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (currentSection != null) ...[
                    Text(
                      currentSection.sectionName,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: palette.accentGold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentSection.summaryHi,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 13,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...currentSection.mantras.map(
                      (mantra) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GlassPill(
                                label: 'मंत्र ${mantra.number}',
                                accentColor: palette.accentGold,
                              ),
                              const SizedBox(height: 12),
                              SelectableText(
                                mantra.sanskrit,
                                style: GoogleFonts.notoSansDevanagari(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  height: 1.55,
                                  color: palette.accentGold,
                                ),
                              ),
                              if (mantra.transliteration.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                SelectableText(
                                  mantra.transliteration,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                              const Divider(height: 18),
                              SelectableText(
                                mantra.translationHi,
                                style: GoogleFonts.notoSansDevanagari(
                                  fontSize: 14,
                                  height: 1.45,
                                ),
                              ),
                              if (mantra.translationEn.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                SelectableText(
                                  mantra.translationEn,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PuranDetailSheet extends StatefulWidget {
  final PuranText puran;
  const PuranDetailSheet({super.key, required this.puran});

  @override
  State<PuranDetailSheet> createState() => _PuranDetailSheetState();
}

class _PuranDetailSheetState extends State<PuranDetailSheet> {
  int _selectedSectionIndex = 0;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final p = widget.puran;
    final currentSection =
        p.sections.isNotEmpty ? p.sections[_selectedSectionIndex] : null;

    return _GlassSheetShell(
      heightFactor: 0.90,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: GoogleFonts.notoSansDevanagari(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      Text(
                        p.subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon:
                      Icon(Icons.picture_as_pdf, color: palette.accentSaffron),
                  tooltip: 'Read Full PDF Scan (Google Drive)',
                  onPressed: () async {
                    await DriveSourcesService().load();
                    final sources = DriveSourcesService().puranas;
                    final source = sources.firstWhere(
                      (s) =>
                          s.id == p.id ||
                          s.id.replaceAll('_', '-') ==
                              p.id.replaceAll('_', '-'),
                      orElse: () => sources.firstWhere(
                        (s) => s.id == 'bhagavat_puran',
                        orElse: () => sources.first,
                      ),
                    );
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DrivePdfScreen(source: source),
                        ),
                      );
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (p.sections.length > 1)
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: p.sections.length,
                itemBuilder: (context, index) {
                  final sec = p.sections[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: ChoiceChip(
                      label: Text(
                        sec.title,
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: index == _selectedSectionIndex,
                      onSelected: (val) {
                        if (val) setState(() => _selectedSectionIndex = index);
                      },
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            GlassPill(
                              label: '${p.versesCount} श्लोक',
                              accentColor: palette.accentGold,
                            ),
                            GlassPill(
                              label:
                                  '${p.skandhasCount} स्कन्ध • ${p.chaptersCount} अध्याय',
                              accentColor: palette.accentSaffron,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          p.overviewHi,
                          style: GoogleFonts.notoSansDevanagari(
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (currentSection != null)
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentSection.title,
                            style: GoogleFonts.notoSansDevanagari(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: palette.accentGold,
                            ),
                          ),
                          if (currentSection.keyShloka.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            GlassCard(
                              tintColor: palette.accentGold,
                              borderRadius: 14,
                              padding: const EdgeInsets.all(12),
                              child: SelectableText(
                                currentSection.keyShloka,
                                style: GoogleFonts.notoSansDevanagari(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: palette.accentGold,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          SelectableText(
                            currentSection.kathaHi,
                            style: GoogleFonts.notoSansDevanagari(
                              fontSize: 15,
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FestivalDetailSheet extends StatelessWidget {
  final Festival festival;
  const FestivalDetailSheet({super.key, required this.festival});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final f = festival;

    return _GlassSheetShell(
      heightFactor: 0.80,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.name,
                        style: GoogleFonts.cinzel(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      Text(
                        'Date: ${f.date}',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Significance',
                          style: GoogleFonts.cinzel(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: palette.accentGold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          f.significance,
                          style: GoogleFonts.outfit(fontSize: 15, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Story & Tradition',
                          style: GoogleFonts.cinzel(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: palette.accentGold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          f.story,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            height: 1.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (f.teenTakeaway.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    GlassCard(
                      tintColor: palette.accentSaffron,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: palette.accentGold,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              f.teenTakeaway,
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
