import 'package:flutter/material.dart';

/// Metadata for a user-selectable sacred backdrop theme.
class SacredBackdropOption {
  final String id;
  final String name;
  final String subtitle;
  final String mantra;
  final String? assetPath;
  final Color accentColor;
  final IconData icon;

  const SacredBackdropOption({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.mantra,
    required this.assetPath,
    required this.accentColor,
    required this.icon,
  });
}

class SacredBackdrops {
  static const String dailyId = 'daily';
  static const String celestialId = 'celestial';

  static const List<SacredBackdropOption> deityPhotos = [
    SacredBackdropOption(
      id: 'shiva',
      name: 'Mahadev Shiva',
      subtitle: 'Kailash Dhyana • Moonlit Peace',
      mantra: 'ॐ नमः शिवाय',
      assetPath: 'assets/images/bg_shiva.jpg',
      accentColor: Color(0xFF7DD3FC),
      icon: Icons.nightlight_round,
    ),
    SacredBackdropOption(
      id: 'krishna',
      name: 'Shri Krishna',
      subtitle: 'Vrindavan Bansuri • Yamuna Glow',
      mantra: 'ॐ नमो भगवते वासुदेवाय',
      assetPath: 'assets/images/bg_krishna.jpg',
      accentColor: Color(0xFFFFD166),
      icon: Icons.music_note_rounded,
    ),
    SacredBackdropOption(
      id: 'rama',
      name: 'Shri Rama',
      subtitle: 'Ayodhya Dawn • Maryada Grace',
      mantra: 'श्री राम जय राम जय जय राम',
      assetPath: 'assets/images/bg_rama.jpg',
      accentColor: Color(0xFFFF9F43),
      icon: Icons.wb_sunny_rounded,
    ),
    SacredBackdropOption(
      id: 'ganesha',
      name: 'Siddhi Vinayaka',
      subtitle: 'Vighnaharta • Temple Diya Lotus',
      mantra: 'ॐ गं गणपतये नमः',
      assetPath: 'assets/images/bg_ganesha.jpg',
      accentColor: Color(0xFFFB7185),
      icon: Icons.brightness_7_rounded,
    ),
    SacredBackdropOption(
      id: 'devi',
      name: 'Maa Durga Devi',
      subtitle: 'Shakti Lotus • Cosmic Grace',
      mantra: 'ॐ दुं दुर्गायै नमः',
      assetPath: 'assets/images/bg_devi.jpg',
      accentColor: Color(0xFFF472B6),
      icon: Icons.auto_awesome,
    ),
    SacredBackdropOption(
      id: 'hanuman',
      name: 'Veer Hanuman',
      subtitle: 'Suryodaya Bhakti • Strength',
      mantra: 'ॐ हं हनुमते नमः',
      assetPath: 'assets/images/bg_hanuman.jpg',
      accentColor: Color(0xFFFF8C24),
      icon: Icons.local_fire_department_rounded,
    ),
  ];

  static const SacredBackdropOption dailyOption = SacredBackdropOption(
    id: dailyId,
    name: 'Daily Darshan',
    subtitle: 'Auto-matches today’s sacred Vara',
    mantra: '॥ नित्य नव दर्शनम् ॥',
    assetPath: null,
    accentColor: Color(0xFFFFD166),
    icon: Icons.auto_mode_rounded,
  );

  static const SacredBackdropOption celestialOption = SacredBackdropOption(
    id: celestialId,
    name: 'Celestial Glass',
    subtitle: 'Pure cosmic gradient aurora',
    mantra: 'ॐ शान्तिः शान्तिः शान्तिः',
    assetPath: null,
    accentColor: Color(0xFFA78BFA),
    icon: Icons.gradient_rounded,
  );

  static List<SacredBackdropOption> get allChoices => [
        dailyOption,
        ...deityPhotos,
        celestialOption,
      ];

  /// Returns the weekday-aligned deity when `id == 'daily'`, otherwise the chosen option.
  static SacredBackdropOption resolve(String id, {DateTime? now}) {
    if (id == celestialId) return celestialOption;
    if (id == dailyId) {
      final weekday = (now ?? DateTime.now()).weekday;
      // Traditional Hindu Vara mapping:
      // Mon -> Shiva, Tue -> Hanuman, Wed -> Ganesha, Thu -> Rama,
      // Fri -> Devi, Sat -> Krishna/Shani devotion, Sun -> Surya/Rama
      switch (weekday) {
        case DateTime.monday:
          return deityPhotos[0]; // Shiva
        case DateTime.tuesday:
          return deityPhotos[5]; // Hanuman
        case DateTime.wednesday:
          return deityPhotos[3]; // Ganesha
        case DateTime.thursday:
          return deityPhotos[2]; // Rama
        case DateTime.friday:
          return deityPhotos[4]; // Devi
        case DateTime.saturday:
          return deityPhotos[1]; // Krishna
        case DateTime.sunday:
        default:
          return deityPhotos[2]; // Rama (Surya Vamsha)
      }
    }
    return deityPhotos.firstWhere(
      (d) => d.id == id,
      orElse: () => deityPhotos.first,
    );
  }
}
