import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/prefs_service.dart';
import '../models/devanagari_search.dart';
import '../models/models.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';

/// Full-screen distraction-free Scripture reader with Devanagari search & font scale.
class ScriptureReaderScreen extends StatefulWidget {
  final ScriptureItem scripture;

  const ScriptureReaderScreen({super.key, required this.scripture});

  @override
  State<ScriptureReaderScreen> createState() => _ScriptureReaderScreenState();
}

class _ScriptureReaderScreenState extends State<ScriptureReaderScreen> {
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
    final chapters = widget.scripture.chapters;
    final currentChapter =
        chapters.isNotEmpty ? chapters[_selectedChapterIndex] : null;

    final filteredVerses = (currentChapter?.verses ?? []).where((v) {
      if (_verseQuery.isEmpty) return true;
      final q = _verseQuery.toLowerCase();
      return DevanagariSearch.matches(v.sanskrit, _verseQuery) ||
          v.translation.toLowerCase().contains(q) ||
          v.transliteration.toLowerCase().contains(q) ||
          v.meaning.toLowerCase().contains(q);
    }).toList();

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(widget.scripture.title),
          actions: [
            IconButton(
              icon: const Icon(Icons.text_decrease_rounded, size: 20),
              tooltip: 'Smaller text',
              onPressed: () async {
                final next = (_fontSize - 1.5).clamp(13.0, 26.0);
                await PrefsService.setReaderFontSize(next);
                setState(() => _fontSize = next);
              },
            ),
            IconButton(
              icon: const Icon(Icons.text_increase_rounded, size: 20),
              tooltip: 'Larger text',
              onPressed: () async {
                final next = (_fontSize + 1.5).clamp(13.0, 26.0);
                await PrefsService.setReaderFontSize(next);
                setState(() => _fontSize = next);
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                borderRadius: 16,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search Sanskrit or English verse...',
                    prefixIcon: Icon(Icons.search, color: palette.accentGold),
                    border: InputBorder.none,
                  ),
                  onChanged: (v) => setState(() => _verseQuery = v),
                ),
              ),
            ),
            if (chapters.length > 1)
              SizedBox(
                height: 46,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: chapters.length,
                  itemBuilder: (context, index) {
                    final ch = chapters[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: ChoiceChip(
                        label: Text('Ch ${ch.number}: ${ch.name}'),
                        selected: index == _selectedChapterIndex,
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
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                      itemCount: filteredVerses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final verse = filteredVerses[index];
                        final verseKey =
                            '${widget.scripture.id}_${currentChapter.number}_${verse.number}';
                        final isBookmarked =
                            PrefsService.isBookmarked(verseKey);

                        return GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                          await PrefsService
                                              .saveReadingProgress(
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
      ),
    );
  }
}
