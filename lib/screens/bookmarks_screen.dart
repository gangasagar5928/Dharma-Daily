import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';
import 'detail_sheets.dart';

class _ResolvedVerse {
  final String key;
  final String sourceTitle;
  final Verse verse;

  const _ResolvedVerse({
    required this.key,
    required this.sourceTitle,
    required this.verse,
  });
}

/// Dedicated Saved Shlokas & Favorite Rituals Manager.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  String _filter = 'All';

  List<_ResolvedVerse> _resolveSavedVerses(DataService ds) {
    final saved = PrefsService.bookmarkedVerses;
    final out = <_ResolvedVerse>[];

    for (final key in saved) {
      if (key.startsWith('pulse_')) {
        final parts = key.split('_');
        final hash = parts.length >= 3 ? int.tryParse(parts.last) : null;
        final match = ds.allWisdomVerses.where(
          (v) => hash != null && v.sanskrit.hashCode == hash,
        );
        if (match.isNotEmpty) {
          out.add(
            _ResolvedVerse(
              key: key,
              sourceTitle: 'Verse Pulse',
              verse: match.first,
            ),
          );
          continue;
        }
      }

      for (final s in ds.scriptures) {
        if (key.startsWith('${s.id}_')) {
          final rest = key.substring(s.id.length + 1).split('_');
          if (rest.length == 2) {
            final chNum = int.tryParse(rest[0]);
            final vNum = int.tryParse(rest[1]);
            for (final ch in s.chapters) {
              if (ch.number == chNum) {
                for (final v in ch.verses) {
                  if (v.number == vNum) {
                    out.add(
                      _ResolvedVerse(
                        key: key,
                        sourceTitle: '${s.title} • Ch $chNum',
                        verse: v,
                      ),
                    );
                  }
                }
              }
            }
          }
        }
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final ds = DataService();
    final palette = AppTheme.glassPalette(context);
    final savedVerses = _resolveSavedVerses(ds);
    final favTraditions = ds.traditions
        .where((t) => PrefsService.favoriteTraditions.contains(t.id))
        .toList();

    final showVerses = _filter == 'All' || _filter == 'Shlokas';
    final showRituals = _filter == 'All' || _filter == 'Rituals';

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('SAVED SANCTUARY'),
          actions: [
            if (savedVerses.isNotEmpty)
              IconButton(
                icon: Icon(Icons.copy_all_rounded, color: palette.accentGold),
                tooltip: 'Copy All Saved Verses',
                onPressed: () {
                  final text = savedVerses
                      .map(
                        (rv) =>
                            '${rv.sourceTitle} #${rv.verse.number}\n${rv.verse.sanskrit}\n${rv.verse.translation}',
                      )
                      .join('\n\n---\n\n');
                  Clipboard.setData(ClipboardData(text: text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Saved verses copied as readable text'),
                    ),
                  );
                },
              ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: ['All', 'Shlokas', 'Rituals'].map((f) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      selectedColor:
                          palette.accentSaffron.withValues(alpha: 0.35),
                      onSelected: (v) {
                        if (v) setState(() => _filter = f);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: (savedVerses.isEmpty && favTraditions.isEmpty)
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: GlassCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bookmark_border_rounded,
                                size: 42,
                                color: palette.accentGold,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No Saved Items Yet',
                                style: GoogleFonts.cinzel(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: palette.accentGold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Bookmark any shloka or heart a ritual to keep your personal spiritual collection here.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                      children: [
                        if (showVerses && savedVerses.isNotEmpty) ...[
                          Text(
                            'Bookmarked Shlokas (${savedVerses.length})',
                            style: GoogleFonts.cinzel(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: palette.accentGold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...savedVerses.map(
                            (rv) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GlassCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        GlassPill(
                                          label:
                                              '${rv.sourceTitle} #${rv.verse.number}',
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
                                                        '${rv.verse.sanskrit}\n\n${rv.verse.translation}',
                                                  ),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: Icon(
                                                Icons.bookmark_remove_outlined,
                                                color: palette.alertCrimson,
                                              ),
                                              onPressed: () async {
                                                await PrefsService
                                                    .toggleBookmark(rv.key);
                                                setState(() {});
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      rv.verse.sanskrit,
                                      style: GoogleFonts.notoSansDevanagari(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: palette.accentGold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      rv.verse.translation,
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (showRituals && favTraditions.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Favorite Rituals (${favTraditions.length})',
                            style: GoogleFonts.cinzel(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: palette.accentGold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...favTraditions.map(
                            (t) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GlassCard(
                                onTap: () => showTraditionSheet(context, t),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.favorite,
                                      color: palette.alertCrimson,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t.title,
                                            style: GoogleFonts.cinzel(
                                              fontWeight: FontWeight.bold,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            t.subtitle,
                                            style: GoogleFonts.outfit(
                                              fontSize: 12,
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      color: palette.accentGold,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
