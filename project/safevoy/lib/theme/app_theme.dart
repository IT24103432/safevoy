import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color bg = Color(0xFF0D110D);
  static const Color bgDeep = Color(0xFF080C08);
  static const Color card = Color(0xFF1A1F1A);
  static const Color cardDark = Color(0xFF141914);
  static const Color cardPurple = Color(0xFF1E1B3A);
  static const Color bubbleGreen = Color(0xFF1A3028);

  // Accents
  static const Color yellow = Color(0xFFFBBF24);
  static const Color yellowGlow = Color(0x55FBBF24);
  static const Color green = Color(0xFF4ADE80);
  static const Color darkGreen = Color(0xFF085041);
  static const Color forestGreen = Color(0xFF1A3A2A);
  static const Color red = Color(0xFFEF4444);
  static const Color redDark = Color(0xFF3A1010);

  // Text
  static const Color textPrimary = Color(0xFFEFEFEF);
  static const Color textSecondary = Color(0xFFB0BAB5);
  static const Color textMuted = Color(0xFF6A7A70);
  static const Color textItalic = Color(0xFF4A5A50);

  // Borders
  static const Color border = Color(0xFF252A25);
  static const Color borderLight = Color(0xFF2A3A2A);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.yellow,
          secondary: AppColors.green,
          surface: AppColors.card,
        ),
        useMaterial3: true,
      );
}