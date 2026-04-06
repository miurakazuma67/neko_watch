import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primaryColor = Color(0xFF1A56DB);
  static const accentGold = Color(0xFFF59E0B);
  static const accentGoldLight = Color(0xFFF0C060);
  static const backgroundDark = Color(0xFF0A0A0C);
  static const surfaceDark = Color(0xFF111115);
  static const successGreen = Color(0xFF50E0A0);
  static const errorRed = Color(0xFFEF4444);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryColor,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.backgroundDark,
      fontFamily: GoogleFonts.notoSansJp().fontFamily,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSansJp(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surfaceDark,
        elevation: 2,
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.accentGold.withOpacity(0.15),
        labelStyle: GoogleFonts.notoSansJp(
          fontSize: 13,
          color: AppColors.accentGold,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  static TextStyle get monoStyle => GoogleFonts.dmMono(
        fontSize: 12,
        color: Colors.white70,
      );

  static TextStyle get hudStyle => GoogleFonts.dmMono(
        fontSize: 13,
        letterSpacing: 0.18 * 13,
        color: AppColors.accentGold,
      );

  static TextStyle get descriptionStyle => GoogleFonts.notoSansJp(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: Colors.white,
        height: 1.7,
      );
}
