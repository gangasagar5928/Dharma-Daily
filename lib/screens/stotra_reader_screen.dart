import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/prefs_service.dart';
import '../models/models.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';

/// Full-screen Stotra & Aarti reader with built-in Chanting Focus Timer.
class StotraReaderScreen extends StatefulWidget {
  final StotraText stotra;

  const StotraReaderScreen({super.key, required this.stotra});

  @override
  State<StotraReaderScreen> createState() => _StotraReaderScreenState();
}

class _StotraReaderScreenState extends State<StotraReaderScreen> {
  double _fontSize = PrefsService.readerFontSize;
  int _timerMinutes = 3;
  int _remainingSec = 180;
  bool _running = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    SadhanaService.recordActivity('stotra', punyaReward: 10);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_remainingSec <= 0) {
      _remainingSec = _timerMinutes * 60;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remainingSec <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        await SadhanaService.recordActivity('chant_timer', punyaReward: 15);
        if (mounted) {
          setState(() {
            _remainingSec = 0;
            _running = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chanting session complete! (+15 Punya)'),
            ),
          );
        }
      } else {
        setState(() => _remainingSec--);
      }
    });
  }

  String _fmtClock(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final st = widget.stotra;

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(st.title),
          actions: [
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
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Chant Focus Timer Card
            GlassCard(
              tintColor: palette.accentSaffron,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, color: palette.accentGold),
                      const SizedBox(width: 8),
                      Text(
                        'Chant Focus Timer',
                        style: GoogleFonts.cinzel(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: palette.accentGold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _fmtClock(_remainingSec),
                        style: GoogleFonts.cinzel(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ...[1, 3, 5, 11].map((min) {
                        final selected = _timerMinutes == min;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text('${min}m'),
                            selected: selected,
                            onSelected: (v) {
                              if (!v) return;
                              _timer?.cancel();
                              setState(() {
                                _running = false;
                                _timerMinutes = min;
                                _remainingSec = min * 60;
                              });
                            },
                          ),
                        );
                      }),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _toggleTimer,
                        icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                        label: Text(_running ? 'Pause' : 'Start'),
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accentSaffron,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              tintColor: palette.auspiciousGreen,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.spa_outlined, color: palette.auspiciousGreen),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${st.titleHi} • ${st.deity}\n${st.benefit}',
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
            const SizedBox(height: 14),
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
    );
  }
}
