import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data/data_service.dart';
import 'data/prefs_service.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/detail_sheets.dart';
import 'screens/drive_pdf_screen.dart';
import 'screens/home_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/library_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/sadhana_screen.dart';
import 'screens/share_wisdom_screen.dart';
import 'screens/timeline_screen.dart';
import 'screens/updates_screen.dart';
import 'services/leaderboard_service.dart';
import 'services/notification_service.dart';
import 'services/sadhana_service.dart';
import 'theme.dart';
import 'widgets/backdrop_picker_sheet.dart';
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
  bool _showOnboarding = false;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
        onNavigateTab: _onNavigateTab,
        onThemeChanged: widget.onThemeChanged,
      ),
      const CalendarScreen(),
      const LibraryScreen(),
      SadhanaScreen(onThemeChanged: widget.onThemeChanged),
    ];
    _showOnboarding = !PrefsService.onboardingComplete;
    _loadData();
  }

  Future<void> _loadData() async {
    final ds = DataService();
    await ds.loadAllData();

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

    if (PrefsService.leaderboardPendingSync) {
      LeaderboardService.syncProfile();
    }
  }

  void _onNavigateTab(int index) {
    setState(() => _currentIndex = index);
  }

  Future<void> _handleBackPress() async {
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return;
    }
    final palette = AppTheme.glassPalette(context);
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => GlassDialog(
        title: Text(
          'Exit Dharma Daily?',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            fontSize: 19,
            color: palette.accentGold,
          ),
        ),
        content: Text(
          'Do you want to exit?',
          style: GoogleFonts.outfit(
            fontSize: 15,
            color: palette.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Stay',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: palette.accentSaffron,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    if (_isLoading) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _handleBackPress();
        },
        child: CelestialBackdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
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
        ),
      );
    }

    if (_showOnboarding) {
      return OnboardingScreen(
        onFinished: () => setState(() => _showOnboarding = false),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackPress();
      },
      child: CelestialBackdrop(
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
      ),
    );
  }

  Widget _buildGlassDrawer(BuildContext context, GlassPalette palette) {
    final streak = SadhanaService.getStreakCount();
    final emblem =
        kDharmaEmblems[PrefsService.userAvatarIndex % kDharmaEmblems.length];

    return Drawer(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.backgroundGradient[1].withValues(alpha: 0.92),
                  palette.backgroundGradient.first.withValues(alpha: 0.96),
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
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: palette.accentGold.withValues(alpha: 0.18),
                              border: Border.all(color: palette.accentGold),
                            ),
                            child: Text(
                              emblem.symbol,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  PrefsService.userName,
                                  style: GoogleFonts.cinzel(
                                    color: palette.accentGold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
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
                  icon: Icons.view_timeline_outlined,
                  title: 'Daily Muhurta Timeline',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TimelineScreen(date: DateTime.now()),
                      ),
                    );
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.calendar_month_outlined,
                  title: 'Panchang Month Grid',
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
                  icon: Icons.bookmarks_outlined,
                  title: 'Saved Sanctuary',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BookmarksScreen(),
                      ),
                    );
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.leaderboard_rounded,
                  title: 'Sangha Leaderboard',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LeaderboardScreen(),
                      ),
                    );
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
                  icon: Icons.share_outlined,
                  title: 'Share Dharma Wisdom Card',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ShareWisdomScreen(),
                      ),
                    );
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
                  icon: Icons.wallpaper_rounded,
                  title: 'Sacred Deity Backdrop',
                  onTap: () {
                    Navigator.pop(context);
                    showBackdropPickerSheet(context);
                  },
                ),
                _drawerTile(
                  palette,
                  icon: Icons.person_outline_rounded,
                  title: 'Profile, Emblem & Settings',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(
                          onThemeChanged: widget.onThemeChanged,
                        ),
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
                _drawerTile(
                  palette,
                  icon: Icons.new_releases_outlined,
                  title: "What's New in v2.1",
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UpdatesScreen(),
                      ),
                    );
                  },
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
