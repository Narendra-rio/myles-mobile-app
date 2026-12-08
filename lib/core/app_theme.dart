import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color canvas = Color(0xFFFFFBEB);
  static const Color softSurface = Color(0xFFFFE9A6);
  static const Color inputFill = Color(0xFFFFF8E1);
  static const Color card = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF3F51B5);
  static const Color accent = Color(0xFFFFC107);
  static const Color textPrimary = Color(0xFF1E2445);
  static const Color textMuted = Color(0xFF5C6280);
  static const Color softIndigo = Color(0xFFE0E7FF);
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF15803D);

  static const Color shadowSoft = Color(0x141E2445);
  static const Color shadowPrimary = Color(0x3D3F51B5);
}

class AppTheme {
  static ThemeData get lightTheme {
    final baseTheme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.card,
        error: AppColors.error,
      ),
    );

    return baseTheme.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}