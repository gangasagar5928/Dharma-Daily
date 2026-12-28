import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../models/devanagari_search.dart';
import '../models/models.dart';
import '../models/regional_festival.dart';
import '../theme.dart';
import '../widgets/glass_components.dart';
import 'bookmarks_screen.dart';
import 'detail_sheets.dart';
import 'drive_pdf_screen.dart';
import 'scripture_reader_screen.dart';
import 'stotra_reader_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _matchesQuery(String text) {
    if (_searchQuery.isEmpty) return true;
    return text.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        DevanagariSearch.matches(text, _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    final ds = DataService();
    final palette = AppTheme.glassPalette(context);

    final filteredScriptures = ds.scriptures.where((s) {
      return _matchesQuery(s.title) ||
          _matchesQuery(s.subtitle) ||
          _matchesQuery(s.author) ||
          s.flatVerses.any(
            (v) =>
                DevanagariSearch.matches(v.sanskrit, _searchQuery) ||
                v.translation
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()),
          );
    }).toList();

    final filteredVedas = ds.vedas.where((v) {
      return _matchesQuery(v.name) ||
          _matchesQuery(v.nameHi) ||
          _matchesQuery(v.subtitle);
    }).toList();

    final filteredPuranas = ds.puranas.where((p) {
      return _matchesQuery(p.name) || _matchesQuery(p.subtitle);
    }).toList();

    final filteredStotras = ds.stotras.where((st) {
      return _matchesQuery(st.title) ||
          _matchesQuery(st.titleHi) ||
          _matchesQuery(st.deity) ||
          _matchesQuery(st.category);
    }).toList();

    final filteredTraditions = ds.traditions.where((t) {
      final matchesText = _matchesQuery(t.title) ||
          _matchesQuery(t.titleHi) ||
          _matchesQuery(t.subtitle) ||
          _matchesQuery(t.category);
      final matchesCat =
          _selectedCategory == 'All' || t.category == _selectedCategory;
      return matchesText && matchesCat;
    }).toList();

    final lastId = PrefsService.getLastReadScripture();
    final lastScripture = ds.scriptures.isNotEmpty
        ? ds.scriptures.firstWhere(
            (s) => s.id == lastId,
            orElse: () => ds.scriptures.first,
          )
        : null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('DHARMA LIBRARY'),
        actions: [
          IconButton(
            icon: Icon(Icons.bookmarks_outlined, color: palette.accentGold),
            tooltip: 'Saved Shlokas & Rituals',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookmarksScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.cloud_download, color: palette.accentGold),
            tooltip: 'Google Drive PDF Vault',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DriveLibraryScreen()),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: GlassCard(
              borderRadius: 999,
              padding: const EdgeInsets.all(4),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: liquidTabIndicator(palette),
                labelColor: palette.accentGold,
                unselectedLabelColor: palette.textSecondary,
                labelStyle: GoogleFonts.cinzel(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
                tabs: const [
                  Tab(height: 34, text: 'Scriptures'),
                  Tab(height: 34, text: 'चार वेद (Vedas)'),
                  Tab(height: 34, text: 'अष्टादश पुराण'),
                  Tab(height: 34, text: 'Stotras & Aartis'),
                  Tab(height: 34, text: 'Traditions'),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              borderRadius: 16,
              child: TextField(
                decoration: InputDecoration(
                  hintText:
                      'Search Sanskrit (Devanagari), Gita, Vedas, Stotras...',
                  prefixIcon: Icon(Icons.search, color: palette.accentGold),
                  border: InputBorder.none,
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildScriptureList(
                  context,
                  palette,
                  filteredScriptures,
                  lastScripture,
                ),
                _buildVedasList(context, palette, filteredVedas),
                _buildPuransList(context, palette, filteredPuranas),
                _buildStotrasList(context, palette, filteredStotras),
                _buildTraditionList(context, palette, filteredTraditions),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScriptureList(
    BuildContext context,
    GlassPalette palette,
    List<ScriptureItem> scriptures,
    ScriptureItem? lastScripture,
  ) {
    if (scriptures.isEmpty) {
      return const Center(child: Text('No scriptures match your search.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      itemCount: scriptures.length + (lastScripture != null ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (lastScripture != null && index == 0) {
          final ch = PrefsService.getLastReadChapter(lastScripture.id);
          return GlassCard(
            tintColor: palette.accentSaffron,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScriptureReaderScreen(scripture: lastScripture),
              ),
            ).then((_) => setState(() {})),
            child: Row(
              children: [
                Icon(Icons.play_circle_fill,
                    color: palette.accentGold, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CONTINUE READING',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: palette.accentSaffron,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Text(
                        '${lastScripture.title} • Chapter $ch',
                        style: GoogleFonts.cinzel(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios,
                    size: 15, color: palette.accentGold),
              ],
            ),
          );
        }

        final s = scriptures[lastScripture != null ? index - 1 : index];
        return GlassCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ScriptureReaderScreen(scripture: s),
            ),
          ).then((_) => setState(() {})),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.accentGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    Icon(Icons.menu_book, color: palette.accentGold, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      style: GoogleFonts.cinzel(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.subtitle,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: palette.accentGold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s.author} • ${s.chapters.length} Chapters • ${s.flatVerses.length} Verses',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: palette.textSecondary),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVedasList(
    BuildContext context,
    GlassPalette palette,
    List<VedaText> vedas,
  ) {
    if (vedas.isEmpty) {
      return const Center(child: Text('No Vedas found.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      itemCount: vedas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final v = vedas[index];
        return GlassCard(
          tintColor: palette.accentSaffron,
          onTap: () => showVedaSheet(context, v),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.accentSaffron.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.history_edu,
                  color: palette.accentSaffron,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v.nameHi,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: palette.accentGold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      v.subtitle,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${v.sections.length} Suktas • ${v.totalMandalas} मण्डल • ${v.totalSuktas} ऋचाएं',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: palette.accentSaffron,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: palette.accentGold),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPuransList(
    BuildContext context,
    GlassPalette palette,
    List<PuranText> puranas,
  ) {
    if (puranas.isEmpty) {
      return const Center(child: Text('No Purans found.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      itemCount: puranas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final p = puranas[index];
        return GlassCard(
          onTap: () => showPuranSheet(context, p),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.orbSecondary.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.auto_stories,
                  color: palette.accentGold,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      p.subtitle,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${p.versesCount} श्लोक • ${p.sections.length} Kathas',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: palette.accentGold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: palette.textSecondary),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStotrasList(
    BuildContext context,
    GlassPalette palette,
    List<StotraText> stotras,
  ) {
    if (stotras.isEmpty) {
      return const Center(child: Text('No Stotras or Aartis found.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      itemCount: stotras.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final st = stotras[index];
        return GlassCard(
          tintColor: palette.accentGold,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StotraReaderScreen(stotra: st),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.accentGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.music_note_rounded,
                  color: palette.accentGold,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      st.title,
                      style: GoogleFonts.cinzel(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      '${st.titleHi} • ${st.deity}',
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 13,
                        color: palette.accentGold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${st.category} • ${st.verses.length} Verses',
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
        );
      },
    );
  }

  Widget _buildTraditionList(
    BuildContext context,
    GlassPalette palette,
    List<Tradition> traditions,
  ) {
    final cats = <String>{'All'};
    for (final t in DataService().traditions) {
      if (t.category.isNotEmpty) cats.add(t.category);
    }
    final categories = cats.toList();
    final regionalHighlights = RegionalFestivalFilter.getRegionFestivals(
      PrefsService.region.contains('South')
          ? IndianRegion.southIndia
          : PrefsService.region.contains('West') ||
                  PrefsService.region.contains('Gujarat')
              ? IndianRegion.westIndia
              : IndianRegion.northIndia,
    );

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat, style: const TextStyle(fontSize: 12)),
                  selected: isSelected,
                  selectedColor: palette.accentSaffron.withValues(alpha: 0.32),
                  onSelected: (val) {
                    if (val) setState(() => _selectedCategory = cat);
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            borderRadius: 14,
            child: Row(
              children: [
                Icon(Icons.place_outlined, size: 16, color: palette.accentGold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${PrefsService.region}: ${regionalHighlights.join(', ')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: traditions.isEmpty
              ? const Center(child: Text('No traditions found.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                  itemCount: traditions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final t = traditions[index];
                    return GlassCard(
                      onTap: () => showTraditionSheet(context, t),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: palette.auspiciousGreen.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.science_outlined,
                              color: palette.auspiciousGreen,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${t.titleHi} (${t.title})',
                                  style: GoogleFonts.notoSansDevanagari(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  t.subtitle,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    color: palette.accentGold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  t.category,
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: palette.auspiciousGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: palette.textSecondary,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
