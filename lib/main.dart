import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data/data_service.dart';
import 'data/prefs_service.dart';
import 'screens/calendar_screen.dart';
import 'screens/detail_sheets.dart';
import 'screens/drive_pdf_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/sadhana_screen.dart';
import 'services/notification_service.dart';
import 'services/sadhana_service.dart';
import 'theme.dart';
import 'widgets/glass_components.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PrefsService.init();
  await NotificationService.init(requestPermissions: true);
  runApp(const DharmaDailyApp());
}

class DharmaDailyApp extends StatefulWidget {
  const DharmaDailyApp({super.key});

  static DharmaDailyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<DharmaDailyAppState>();

  @override
  State<DharmaDailyApp> createState() => DharmaDailyAppState();
}

class DharmaDailyAppState extends State<DharmaDailyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = _getThemeModeFromIndex(PrefsService.themeModeIndex);
  }

  ThemeMode _getThemeModeFromIndex(int index) {
    switch (index) {
      case 0:
        return ThemeMode.system;
      case 2:
        return ThemeMode.light;
      case 1:
      default:
        return ThemeMode.dark;
    }
  }

  void setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    int index = 1;
    if (mode == ThemeMode.system) index = 0;
    if (mode == ThemeMode.light) index = 2;
    PrefsService.setThemeModeIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dharma Daily',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: MainNavigationScreen(onThemeChanged: setThemeMode),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;

  const MainNavigationScreen({super.key, required this.onThemeChanged});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(onNavigateTab: _onNavigateTab),
      const CalendarScreen(),
      const LibraryScreen(),
      SadhanaScreen(onThemeChanged: widget.onThemeChanged),
    ];
    _loadData();
  }

  Future<void> _loadData() async {
    final ds = DataService();
    await ds.loadAllData();

    // Schedule 5-6 hour Verse Time Pulse & daily Sadhana notifications
    final todayPanchang = ds.getPanchangOrCompute(
      DateTime.now(),
      region: PrefsService.region,
    );
    await NotificationService.scheduleAllHooks(
      intervalHours: PrefsService.versePulseIntervalHours,
      versePulseEnabled: PrefsService.shlokaAlert,
      panchangEnabled: PrefsService.panchangAlert,
      eveningSadhanaEnabled: PrefsService.eveningReminderAlert,
      festivalEnabled: PrefsService.festivalAlert,
      versePool: ds.allWisdomVerses,
      todayPanchang: todayPanchang,
      streakCount: SadhanaService.getStreakCount(),
    );

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _onNavigateTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    if (_isLoading) {
      return CelestialBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
              tintColor: palette.accentSaffron,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 112,
                      height: 112,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CircularProgressIndicator(color: palette.accentGold),
                  const SizedBox(height: 14),
                  Text(
                    'DHARMA DAILY',
                    style: GoogleFonts.cinzel(
                      color: palette.accentGold,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Awakening sacred offline library...',
                    style: GoogleFonts.outfit(
                      color: palette.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        drawer: _buildGlassDrawer(context, palette),
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: FloatingGlassNavDock(
          currentIndex: _currentIndex,
          onTap: _onNavigateTab,
          items: const [
            GlassNavItem(
              icon: Icons.wb_sunny_outlined,
              activeIcon: Icons.wb_sunny_rounded,
              label: 'Today',
            ),
            GlassNavItem(
              icon: Icons.calendar_month_outlined,
              activeIcon: Icons.calendar_month_rounded,
              label: 'Panchang',
            ),
            GlassNavItem(
              icon: Icons.auto_stories_outlined,
              activeIcon: Icons.auto_stories_rounded,
              label: 'Library',
            ),
            GlassNavItem(
              icon: Icons.spa_outlined,
              activeIcon: Icons.spa_rounded,
              label: 'Sadhana',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassDrawer(BuildContext context, GlassPalette palette) {
    final streak = SadhanaService.getStreakCount();
    final themeIndex = PrefsService.themeModeIndex;

    return Drawer(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.backgroundGradient[1].withValues(alpha: 0.90),
                  palette.backgroundGradient.first.withValues(alpha: 0.95),
                ],
              ),
              border: Border(
                right: BorderSide(color: palette.glassBorder, width: 1),
              ),
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        palette.accentSaffron.withValues(alpha: 0.25),
                        palette.accentGold.withValues(alpha: 0.08),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/images/app_logo.png',
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DHARMA DAILY',
                                  style: GoogleFonts.cinzel(
                                    color: palette.accentGold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  '॥ धर्मो रक्षति रक्षितः ॥',
                                  style: GoogleFonts.notoSansDevanagari(
                                    color: palette.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GlassPill(
                        label:
                            '$streak Day Streak • ${PrefsService.punyaPoints} Punya',
                        icon: Icons.local_fire_department_rounded,
                        accentColor: palette.accentSaffron,
                      ),
                    ],
                  ),
                ),
                _drawerTile(
                  palette,
                  icon: Icons.wb_sunny_outlined,
                  title: 'Today Dashboard',
                  onTap: () {
                    Navigator.pop(context);
                    _onNavigateTab(0);
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.calendar_month_outlined,
                  title: 'Panchang & Choghadiya',
                  onTap: () {
                    Navigator.pop(context);
                    _onNavigateTab(1);
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.auto_stories_outlined,
                  title: 'Scriptures, Vedas & Stotras',
                  onTap: () {
                    Navigator.pop(context);
                    _onNavigateTab(2);
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.spa_outlined,
                  title: '108 Japa Mala & Sadhana',
                  onTap: () {
                    Navigator.pop(context);
                    _onNavigateTab(3);
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.cloud_download_outlined,
                  title: 'Cloud PDF Vault (Vedas/Purans)',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DriveLibraryScreen(),
                      ),
                    );
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.notifications_active_outlined,
                  title: '5–6h Verse Pulse Settings',
                  onTap: () {
                    Navigator.pop(context);
                    showNotificationSheet(context);
                  },
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Text(
                    'Frost Glass Theme',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Dark'),
                        selected: themeIndex == 1,
                        onSelected: (_) =>
                            widget.onThemeChanged(ThemeMode.dark),
                      ),
                      ChoiceChip(
                        label: const Text('Light'),
                        selected: themeIndex == 2,
                        onSelected: (_) =>
                            widget.onThemeChanged(ThemeMode.light),
                      ),
                      ChoiceChip(
                        label: const Text('System'),
                        selected: themeIndex == 0,
                        onSelected: (_) =>
                            widget.onThemeChanged(ThemeMode.system),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _drawerTile(
    GlassPalette palette, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: palette.accentGold),
      title: Text(
        title,
        style: GoogleFonts.outfit(color: palette.textPrimary),
      ),
      onTap: onTap,
    );
  }
}
