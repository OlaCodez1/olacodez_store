import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Deep Blue base
  static const bg = Color(0xFF090E1A);
  static const bgSecondary = Color(0xFF0D1526);
  static const surface = Color(0xFF111C33);
  static const surfaceLight = Color(0xFF162040);

  // Neon Cyan accent
  static const cyan = Color(0xFF00F5FF);
  static const cyanDim = Color(0xFF00C4CC);
  static const cyanGlow = Color(0x4000F5FF);

  // Purple accent
  static const purple = Color(0xFF7C3AED);
  static const purpleGlow = Color(0x407C3AED);

  // Pink accent
  static const pink = Color(0xFFFF2D78);
  static const pinkGlow = Color(0x40FF2D78);

  // Glass
  static const glassWhite = Color(0x0DFFFFFF);
  static const glassBorder = Color(0x1AFFFFFF);
  static const glassHighlight = Color(0x26FFFFFF);

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF8899BB);
  static const textMuted = Color(0xFF4A5A7A);

  // Status
  static const success = Color(0xFF00E676);
  static const warning = Color(0xFFFFAB00);
  static const error = Color(0xFFFF5252);

  // Category gradients
  static const List<List<Color>> categoryGradients = [
    [Color(0xFF7C3AED), Color(0xFF3B82F6)], // Purple → Blue
    [Color(0xFF00F5FF), Color(0xFF0070FF)], // Cyan → Blue
    [Color(0xFFFF2D78), Color(0xFF7C3AED)], // Pink → Purple
    [Color(0xFF00E676), Color(0xFF00B0FF)], // Green → Blue
    [Color(0xFFFFAB00), Color(0xFFFF5252)], // Amber → Red
    [Color(0xFF3B82F6), Color(0xFF00F5FF)], // Blue → Cyan
  ];
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg,
      primaryColor: AppColors.cyan,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.cyan,
        secondary: AppColors.purple,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      textTheme: GoogleFonts.spaceGroteskTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: AppColors.cyan,
        unselectedItemColor: AppColors.textMuted,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.glassWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cyan, width: 1.5),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
