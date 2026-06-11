import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary - Deep, professional tones
  static const Color primaryDark = Color(0xFF1A1F36);
  static const Color primaryMedium = Color(0xFF2D3748);
  static const Color primaryLight = Color(0xFF4A5568);

  // Accent - Sophisticated, muted
  static const Color accentGold = Color(0xFFC19A6B);
  static const Color accentTeal = Color(0xFF2C7A7B);
  static const Color accentSage = Color(0xFF84A98C);

  // Backgrounds
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundSecondary = Color(0xFFF7FAFC);
  static const Color backgroundTertiary = Color(0xFFEDF2F7);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color overlay = Color(0x80000000);

  // Text
  static const Color textPrimary = Color(0xFF1A202C);
  static const Color textSecondary = Color(0xFF718096);
  static const Color textTertiary = Color(0xFFA0AEC0);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textGold = Color(0xFFC19A6B);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFEDF2F7);

  // Status Colors
  static const Color success = Color(0xFF38A169);
  static const Color successLight = Color(0xFFE6FFFA);
  static const Color warning = Color(0xFFD69E2E);
  static const Color warningLight = Color(0xFFFEFCBF);
  static const Color error = Color(0xFFC53030);
  static const Color errorLight = Color(0xFFFFF5F5);
  static const Color info = Color(0xFF3182CE);
  static const Color infoLight = Color(0xFFEBF8FF);

  // Shimmer Colors
  static const Color shimmerBase = Color(0xFFE8EDF2);
  static const Color shimmerHighlight = Color(0xFFF5F8FA);

  // Gradient Colors
  static const List<Color> heroGradient = [
    Color(0x00000000),
    Color(0xCC1A1F36),
  ];

  static const List<Color> cardGradient = [
    Color(0x00000000),
    Color(0x99000000),
  ];

  static const List<Color> goldGradient = [
    Color(0xFFC19A6B),
    Color(0xFFD4AF7A),
  ];
}
