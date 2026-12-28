import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/deity_backdrops.dart';
import '../data/prefs_service.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/backdrop_picker_sheet.dart';
import '../widgets/glass_components.dart';
import 'detail_sheets.dart';
import 'onboarding_screen.dart';
import 'updates_screen.dart';

/// User Profile, Avatar/Emblem Customizer, Interests & Advanced Settings Screen.
class ProfileScreen extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;

  const ProfileScreen({super.key, required this.onThemeChanged});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late List<String> _interests;
  late int _avatarIdx;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: PrefsService.userName);
    _interests = List<String>.from(PrefsService.userInterests);
    _avatarIdx = PrefsService.userAvatarIndex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final streak = SadhanaService.getStreakCount();
    final badge = SadhanaService.getCurrentMilestoneBadge(streak: streak);
    final emblem = kDharmaEmblems[_avatarIdx % kDharmaEmblems.length];
    final themeIdx = PrefsService.themeModeIndex;

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('PROFILE & PREFERENCES')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            GlassCard(
              tintColor: palette.accentSaffron,
              child: Column(
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.accentGold.withValues(alpha: 0.18),
                      border: Border.all(color: palette.accentGold, width: 1.5),
                    ),
                    child: Text(
                      emblem.symbol,
                      style: const TextStyle(fontSize: 36),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    PrefsService.userName,
                    style: GoogleFonts.cinzel(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${badge.title} • $streak Day Streak • ${PrefsService.punyaPoints} Punya',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(kDharmaEmblems.length, (i) {
                      final e = kDharmaEmblems[i];
                      final selected = _avatarIdx == i;
                      return ChoiceChip(
                        label: Text('${e.symbol} ${e.title}'),
                        selected: selected,
                        selectedColor:
                            palette.accentSaffron.withValues(alpha: 0.35),
                        onSelected: (_) async {
                          await PrefsService.setUserAvatarIndex(i);
                          setState(() => _avatarIdx = i);
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Display Name',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.check),
                        onPressed: () async {
                          await PrefsService.setUserName(_nameController.text);
                          setState(() {});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Profile updated')),
                            );
                          }
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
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
                    'Your Interests',
                    style: GoogleFonts.cinzel(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kInterestTopics.map((topic) {
                      final active = _interests.contains(topic);
                      return FilterChip(
                        label: Text(topic),
                        selected: active,
                        selectedColor:
                            palette.accentSaffron.withValues(alpha: 0.32),
                        onSelected: (v) async {
                          setState(() {
                            if (v) {
                              _interests.add(topic);
                            } else if (_interests.length > 1) {
                              _interests.remove(topic);
                            }
                          });
                          await PrefsService.setUserInterests(_interests);
                        },
                      );
                    }).toList(),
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
                    'Appearance, Region & Alerts',
                    style: GoogleFonts.cinzel(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: palette.accentGold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Dark Celestial'),
                        selected: themeIdx == 1,
                        onSelected: (_) {
                          widget.onThemeChanged(ThemeMode.dark);
                          setState(() {});
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Light Pearl'),
                        selected: themeIdx == 2,
                        onSelected: (_) {
                          widget.onThemeChanged(ThemeMode.light);
                          setState(() {});
                        },
                      ),
                      ChoiceChip(
                        label: const Text('System'),
                        selected: themeIdx == 0,
                        onSelected: (_) {
                          widget.onThemeChanged(ThemeMode.system);
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.wallpaper_rounded,
                      color: palette.accentSaffron,
                    ),
                    title: const Text('Sacred Deity Backdrop'),
                    subtitle: ValueListenableBuilder<String>(
                      valueListenable: PrefsService.backdropNotifier,
                      builder: (_, id, __) =>
                          Text('Active: ${SacredBackdrops.resolve(id).name}'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showBackdropPickerSheet(context),
                  ),
                  ValueListenableBuilder<String>(
                    valueListenable: PrefsService.backdropNotifier,
                    builder: (_, activeId, __) => DeityBackdropStrip(
                      activeId: activeId,
                      height: 82,
                      onSelected: (id) =>
                          PrefsService.setSelectedBackdropId(id),
                    ),
                  ),
                  const Divider(height: 22),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.notifications_active_outlined,
                      color: palette.accentGold,
                    ),
                    title: const Text('Verse Pulse & Reminders'),
                    subtitle: Text(
                      'Every ${PrefsService.versePulseIntervalHours}h • Morning & Evening',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showNotificationSheet(context),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.new_releases_outlined,
                        color: palette.accentGold),
                    title: const Text("What's New in Dharma Daily"),
                    subtitle: const Text('v2.1 Zero-Flicker Glass & Screens'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UpdatesScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.replay_circle_filled_outlined,
                        color: palette.accentSaffron),
                    title: const Text('Replay Welcome & Setup Tour'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OnboardingScreen(
                            onFinished: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
