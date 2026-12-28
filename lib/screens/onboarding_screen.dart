import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/data_service.dart';
import '../data/prefs_service.dart';
import '../services/notification_service.dart';
import '../services/sadhana_service.dart';
import '../theme.dart';
import '../widgets/backdrop_picker_sheet.dart';
import '../widgets/glass_components.dart';

class DharmaEmblem {
  final String symbol;
  final String title;
  const DharmaEmblem(this.symbol, this.title);
}

const List<DharmaEmblem> kDharmaEmblems = [
  DharmaEmblem('ॐ', 'Omkara'),
  DharmaEmblem('🪷', 'Padma'),
  DharmaEmblem('☀️', 'Surya'),
  DharmaEmblem('🔱', 'Trishul'),
  DharmaEmblem('🪈', 'Venu'),
  DharmaEmblem('🐚', 'Shankha'),
];

const List<String> kInterestTopics = [
  'Bhagavad Gita',
  'Vedas & Upanishads',
  'Daily Panchang',
  'Japa Meditation',
  'Stotras & Aartis',
  'Festival Stories',
  'Vedic Science',
  'Choghadiya Muhurta',
];

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const OnboardingScreen({super.key, required this.onFinished});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  late final TextEditingController _nameController;
  int _page = 0;
  late List<String> _selectedInterests;
  late int _avatarIndex;
  late String _region;
  late int _pulseHours;
  late bool _morningAlert;
  late bool _eveningAlert;
  late String _backdropId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: PrefsService.userName == 'Seeker' ? '' : PrefsService.userName,
    );
    _selectedInterests = List<String>.from(PrefsService.userInterests);
    _avatarIndex = PrefsService.userAvatarIndex;
    _region = PrefsService.region;
    _pulseHours = PrefsService.versePulseIntervalHours;
    _morningAlert = PrefsService.panchangAlert;
    _eveningAlert = PrefsService.eveningReminderAlert;
    _backdropId = PrefsService.selectedBackdropId;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await PrefsService.setUserName(_nameController.text);
    await PrefsService.setUserAvatarIndex(_avatarIndex);
    await PrefsService.setUserInterests(
      _selectedInterests.isEmpty ? ['Bhagavad Gita'] : _selectedInterests,
    );
    await PrefsService.setRegion(_region);
    await PrefsService.setSelectedBackdropId(_backdropId);
    await PrefsService.setVersePulseIntervalHours(_pulseHours);
    await PrefsService.setPanchangAlert(_morningAlert);
    await PrefsService.setEveningReminderAlert(_eveningAlert);
    await PrefsService.setShlokaAlert(true);
    await PrefsService.setOnboardingComplete(true);

    final ds = DataService();
    await NotificationService.scheduleAllHooks(
      intervalHours: _pulseHours,
      versePulseEnabled: true,
      panchangEnabled: _morningAlert,
      eveningSadhanaEnabled: _eveningAlert,
      festivalEnabled: PrefsService.festivalAlert,
      versePool: ds.allWisdomVerses,
      todayPanchang: ds.getPanchangOrCompute(DateTime.now(), region: _region),
      streakCount: SadhanaService.getStreakCount(),
    );

    if (mounted) widget.onFinished();
  }

  void _next() {
    if (_page < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    return CelestialBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: List.generate(4, (i) {
                          final active = i <= _page;
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              height: 5,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: active
                                    ? palette.accentGold
                                    : palette.glassBorder,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    TextButton(
                      onPressed: _completeOnboarding,
                      child: Text(
                        'Skip',
                        style: GoogleFonts.outfit(color: palette.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    _buildWelcomeStep(palette),
                    _buildInterestsStep(palette),
                    _buildProfileStep(palette),
                    _buildPulseStep(palette),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    if (_page > 0) ...[
                      OutlinedButton(
                        onPressed: () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOut,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.textPrimary,
                          side: BorderSide(color: palette.glassBorder),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Back'),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accentSaffron,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          _page == 3 ? 'Begin Dharma Journey' : 'Continue →',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(GlassPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 10),
          GlassCard(
            tintColor: palette.accentSaffron,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/app_logo.png',
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome to Dharma Daily',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cinzel(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: palette.accentGold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your offline Vedic Panchang, Scripture Sanctuary & Daily Sadhana companion.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    height: 1.45,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _featureRow(
            palette,
            Icons.wb_sunny_outlined,
            'Live Panchang & Muhurta Timeline',
            'Tithi, Nakshatra Pada, Choghadiya & Rahu Kaal through 2035.',
          ),
          const SizedBox(height: 10),
          _featureRow(
            palette,
            Icons.auto_stories_outlined,
            'Gita, 4 Vedas, 18 Purans & Stotras',
            'Read offline with Devanagari search, meanings & chant timer.',
          ),
          const SizedBox(height: 10),
          _featureRow(
            palette,
            Icons.notifications_active_outlined,
            '5–6 Hour Verse Time Pulses',
            'Stay anchored with gentle shloka reminders & 108-bead Mala.',
          ),
        ],
      ),
    );
  }

  Widget _featureRow(
    GlassPalette palette,
    IconData icon,
    String title,
    String sub,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: palette.accentGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: palette.accentGold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  sub,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestsStep(GlassPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pick Your Interests',
            style: GoogleFonts.cinzel(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: palette.accentGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose what brings you peace and curiosity. You can update anytime.',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: kInterestTopics.map((topic) {
                final selected = _selectedInterests.contains(topic);
                return FilterChip(
                  label: Text(topic),
                  selected: selected,
                  selectedColor: palette.accentSaffron.withValues(alpha: 0.35),
                  checkmarkColor: palette.accentGold,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedInterests.add(topic);
                      } else {
                        _selectedInterests.remove(topic);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStep(GlassPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set Up Your Profile',
            style: GoogleFonts.cinzel(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: palette.accentGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose your sacred emblem and regional Panchang calendar.',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Emblem',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List.generate(kDharmaEmblems.length, (i) {
                    final e = kDharmaEmblems[i];
                    final active = _avatarIndex == i;
                    return InkWell(
                      onTap: () => setState(() => _avatarIndex = i),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 82,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: active
                              ? palette.accentSaffron.withValues(alpha: 0.28)
                              : palette.glassFillStart,
                          border: Border.all(
                            color: active
                                ? palette.accentGold
                                : palette.glassBorder,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(e.symbol,
                                style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: 4),
                            Text(
                              e.title,
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Your Name (Optional)',
                    hintText: 'e.g., Arjun',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _region,
                  decoration: InputDecoration(
                    labelText: 'Panchang Region',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'North India',
                      child: Text('North India (Purnimanta)'),
                    ),
                    DropdownMenuItem(
                      value: 'South India',
                      child: Text('South India (Amanta)'),
                    ),
                    DropdownMenuItem(
                      value: 'Gujarat & West',
                      child: Text('Gujarat & Western India'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _region = v);
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Sacred Deity Backdrop',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                DeityBackdropStrip(
                  activeId: _backdropId,
                  height: 86,
                  onSelected: (id) {
                    setState(() => _backdropId = id);
                    PrefsService.setSelectedBackdropId(id);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseStep(GlassPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stay Anchored Daily',
            style: GoogleFonts.cinzel(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: palette.accentGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Gentle shloka pulses every few hours keep wisdom effortless.',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            tintColor: palette.accentGold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verse Time Pulse Cadence',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [4, 5, 6, 8].map((h) {
                    return ChoiceChip(
                      label: Text('Every ${h}h'),
                      selected: _pulseHours == h,
                      selectedColor:
                          palette.accentSaffron.withValues(alpha: 0.35),
                      onSelected: (v) {
                        if (v) setState(() => _pulseHours = h);
                      },
                    );
                  }).toList(),
                ),
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Morning Panchang (06:15)'),
                  subtitle: const Text('Tithi, Rahu Kaal & Abhijit Muhurta'),
                  value: _morningAlert,
                  activeThumbColor: palette.accentGold,
                  onChanged: (v) => setState(() => _morningAlert = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Evening Streak Guard (19:30)'),
                  subtitle: const Text('Reminder to protect your daily streak'),
                  value: _eveningAlert,
                  activeThumbColor: palette.accentGold,
                  onChanged: (v) => setState(() => _eveningAlert = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
