import 'package:flutter/material.dart';

class AppColors {
  // Background & Surface
  static const Color background = Color(0xFF0E1117);
  static const Color cardBackground = Color(0xFF161B22);
  static const Color border = Color(0xFF21262D);

  // Trading Actions & Live Indicators
  static const Color priceUp = Color(0xFF00C853);      // Green for gain / tick up
  static const Color priceDown = Color(0xFFFF3D00);    // Red for loss / tick down
  static const Color priceUpFlash = Color(0x3300C853); // Subtle flash fill up
  static const Color priceDownFlash = Color(0x33FF3D00);// Subtle flash fill down

  // Text Colors
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textDisabled = Color(0xFF484F58);

  // Accent / Buttons
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color sellRed = Color(0xFFE53935);
  static const Color buyGreen = Color(0xFF43A047);
}