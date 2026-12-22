import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF05140F);
  static const Color surfaceDark = Color(0xFF0D271E);
  static const Color surface2Dark = Color(0xFF133629);
  static const Color gold = Color(0xFFD9B66F);
  static const Color goldBright = Color(0xFFF2DC9F);
  static const Color textDark = Color(0xFFF8F3E7);
  static const Color mutedDark = Color(0xFFA4B6AA);

  static const Color bgLight = Color(0xFFF4EFE3);
  static const Color surfaceLight = Color(0xFFFFFCF4);
  static const Color textLight = Color(0xFF133126);
  static const Color mutedLight = Color(0xFF4F665B);

  static Color parseHex(String? hex, Color fallback) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    var clean = hex.trim().replaceFirst('#', '');
    if (clean.length == 6) clean = 'FF$clean';
    if (clean.length != 8) return fallback;
    final val = int.tryParse(clean, radix: 16);
    return val == null ? fallback : Color(val);
  }

  static ThemeData darkTheme({Map<String, String> cfg = const {}}) {
    final primary = parseHex(cfg['primary_dark_hex'], gold);
    final bg = parseHex(cfg['bg_dark_hex'], bgDark);
    final surface = parseHex(cfg['surface_dark_hex'], surfaceDark);

    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: const Color(0xFF2C8060),
        surface: surface,
        onPrimary: const Color(0xFF14231A),
        onSurface: textDark,
      ),
      textTheme: GoogleFonts.tajawalTextTheme(base.textTheme).apply(
        bodyColor: textDark,
        displayColor: primary,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: primary.withOpacity(0.24)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: primary,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withOpacity(0.18),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static ThemeData lightTheme({Map<String, String> cfg = const {}}) {
    final primary = parseHex(cfg['primary_light_hex'], const Color(0xFF9A732A));
    final bg = parseHex(cfg['bg_light_hex'], bgLight);

    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: const Color(0xFF1D694B),
        surface: surfaceLight,
        onPrimary: Colors.white,
        onSurface: textLight,
      ),
      textTheme: GoogleFonts.tajawalTextTheme(base.textTheme).apply(
        bodyColor: textLight,
        displayColor: primary,
      ),
      cardTheme: CardThemeData(
        color: surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: primary.withOpacity(0.28)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFFBF7EC),
        foregroundColor: primary,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}
