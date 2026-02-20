import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF0A0E21);
  static const Color cardDark = Color(0xFF1A1F38);
  static const Color cardLight = Color(0xFF232A47);
  static const Color surface = Color(0xFF151A30);

  // Accents
  static const Color accentBlue = Color(0xFF2979FF);
  static const Color accentGreen = Color(0xFF00E676);
  static const Color accentOrange = Color(0xFFFF9100);
  static const Color accentRed = Color(0xFFFF5252);
  static const Color accentPurple = Color(0xFF7C4DFF);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E95B4);
  static const Color textMuted = Color(0xFF5A6180);

  // Glass
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassFill = Color(0x1AFFFFFF);
  static const Color glassFillStrong = Color(0x33FFFFFF);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0D1230), Color(0xFF0A0E21)],
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF2979FF), Color(0xFF1565C0)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E2440), Color(0xFF151A30)],
  );
}
