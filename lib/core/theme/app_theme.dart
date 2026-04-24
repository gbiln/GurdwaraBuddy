import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized theme. Kesari (saffron) and deep indigo accents, chosen to
/// complement Gurmukhi text rendering without competing with it.
class AppTheme {
  static const Color kesari = Color(0xFFE67E22);
  static const Color deepIndigo = Color(0xFF2C3E70);
  static const Color ivory = Color(0xFFFAF7F0);
  static const Color ink = Color(0xFF1B1B1F);

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = _buildTextTheme(base.textTheme, ink);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: kesari,
        brightness: Brightness.light,
      ).copyWith(surface: ivory),
      scaffoldBackgroundColor: ivory,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: ivory,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = _buildTextTheme(base.textTheme, Colors.white);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: kesari,
        brightness: Brightness.dark,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base, Color color) {
    return GoogleFonts.interTextTheme(base).apply(
      bodyColor: color,
      displayColor: color,
    );
  }

  /// Text style for rendering Gurmukhi script. Uses bundled NotoSansGurmukhi.
  static TextStyle gurmukhi({double size = 26, FontWeight weight = FontWeight.w600, Color? color}) {
    return TextStyle(
      fontFamily: 'NotoSansGurmukhi',
      fontSize: size,
      fontWeight: weight,
      height: 1.35,
      color: color,
    );
  }
}
