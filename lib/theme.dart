import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GlassPalette {
  final bool isDark;
  final List<Color> backgroundGradient;
  final Color orbPrimary;
  final Color orbSecondary;
  final Color orbTertiary;
  final Color lensBase;
  final Color glassFillStart;
  final Color glassFillEnd;
  final Color glassBorder;
  final Color specularHighlight;
  final Color specularEdgeDim;
  final Color innerSheen;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentGold;
  final Color accentSaffron;
  final Color auspiciousGreen;
  final Color alertCrimson;

  const GlassPalette({
    required this.isDark,
    required this.backgroundGradient,
    required this.orbPrimary,
    required this.orbSecondary,
    required this.orbTertiary,
    required this.lensBase,
    required this.glassFillStart,
    required this.glassFillEnd,
    required this.glassBorder,
    required this.specularHighlight,
    required this.specularEdgeDim,
    required this.innerSheen,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentGold,
    required this.accentSaffron,
    required this.auspiciousGreen,
    required this.alertCrimson,
  });

  static const GlassPalette dark = GlassPalette(
    isDark: true,
    backgroundGradient: [
      Color(0xFF060814),
      Color(0xFF100E24),
      Color(0xFF1B1020),
    ],
    orbPrimary: Color(0x66FF8F00),
    orbSecondary: Color(0x526C3CE9),
    orbTertiary: Color(0x42D9467A),
    lensBase: Color(0x9A131128),
    glassFillStart: Color(0x30FFFFFF),
    glassFillEnd: Color(0x0CFFFFFF),
    glassBorder: Color(0x42FFFFFF),
    specularHighlight: Color(0xA6FFFFFF),
    specularEdgeDim: Color(0x22FFFFFF),
    innerSheen: Color(0x28FFFFFF),
    textPrimary: Color(0xFFF9F7F2),
    textSecondary: Color(0xFFB8B5C8),
    accentGold: Color(0xFFFFD166),
    accentSaffron: Color(0xFFFF8C24),
    auspiciousGreen: Color(0xFF34D399),
    alertCrimson: Color(0xFFFB7185),
  );

  static const GlassPalette light = GlassPalette(
    isDark: false,
    backgroundGradient: [
      Color(0xFFF7F2E8),
      Color(0xFFFDF8F0),
      Color(0xFFECE6F7),
    ],
    orbPrimary: Color(0x52FFB347),
    orbSecondary: Color(0x3EA78BFA),
    orbTertiary: Color(0x3EF472B6),
    lensBase: Color(0xBAFFFFFF),
    glassFillStart: Color(0xD8FFFFFF),
    glassFillEnd: Color(0x8EFFFFFF),
    glassBorder: Color(0xCCFFFFFF),
    specularHighlight: Color(0xFAFFFFFF),
    specularEdgeDim: Color(0x66FFFFFF),
    innerSheen: Color(0x78FFFFFF),
    textPrimary: Color(0xFF1C1829),
    textSecondary: Color(0xFF5D5772),
    accentGold: Color(0xFFB45309),
    accentSaffron: Color(0xFFD84315),
    auspiciousGreen: Color(0xFF059669),
    alertCrimson: Color(0xFFE11D48),
  );
}

class AppTheme {
  static const Color primarySaffron = Color(0xFFFF8C24);
  static const Color accentGold = Color(0xFFFFD166);
  static const Color deepCrimson = Color(0xFFE11D48);
  static const Color darkBg = Color(0xFF070914);
  static const Color darkSurface = Color(0xFF121024);
  static const Color darkCard = Color(0xFF1B1830);
  static const Color lightBg = Color(0xFFF9F5EC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF4EFE6);

  static GlassPalette glassPalette(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? GlassPalette.dark
        : GlassPalette.light;
  }

  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: primarySaffron,
        secondary: accentGold,
        tertiary: deepCrimson,
        surface: darkSurface,
        onSurface: Color(0xFFF9F7F2),
        onPrimary: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cinzel(
          color: accentGold,
          fontSize: 19,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
        iconTheme: const IconThemeData(color: accentGold),
      ),
      cardTheme: CardThemeData(
        color: darkCard.withValues(alpha: 0.72),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
      ),
      textTheme: GoogleFonts.outfitTextTheme(baseTextTheme).copyWith(
        displayLarge: GoogleFonts.cinzel(
          color: accentGold,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: GoogleFonts.cinzel(
          color: const Color(0xFFF9F7F2),
          fontWeight: FontWeight.w700,
        ),
        titleLarge: GoogleFonts.cinzel(
          color: accentGold,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.outfit(
          color: const Color(0xFFE7E4F0),
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.outfit(
          color: const Color(0xFFB8B5C8),
          fontSize: 14,
        ),
      ),
      dividerColor: Colors.white.withValues(alpha: 0.12),
    );
  }

  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;
    const ink = Color(0xFF1C1829);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFD84315),
        secondary: Color(0xFFB45309),
        tertiary: deepCrimson,
        surface: lightSurface,
        onSurface: ink,
        onPrimary: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cinzel(
          color: const Color(0xFFD84315),
          fontSize: 19,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
        iconTheme: const IconThemeData(color: Color(0xFFD84315)),
      ),
      cardTheme: CardThemeData(
        color: lightSurface.withValues(alpha: 0.78),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        ),
      ),
      textTheme: GoogleFonts.outfitTextTheme(baseTextTheme).copyWith(
        displayLarge: GoogleFonts.cinzel(
          color: const Color(0xFFD84315),
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: GoogleFonts.cinzel(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: GoogleFonts.cinzel(
          color: const Color(0xFFB45309),
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.outfit(color: ink, fontSize: 16),
        bodyMedium: GoogleFonts.outfit(
          color: const Color(0xFF5D5772),
          fontSize: 14,
        ),
      ),
      dividerColor: Colors.black.withValues(alpha: 0.08),
    );
  }
}
