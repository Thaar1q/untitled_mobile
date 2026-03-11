import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Dashboard Mahasiswa D4TI';
  static const String appVersion = '1.0.0';

  // Keys
  static const String userPrefsKey = 'user_prefs';

  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  // Dashboard Gradient Colors
  // Each entry is a [start, end] pair used for card gradients.
  // Colors are derived from the violet accent + status palette in AppTheme.
  static const List<List<Color>> dashboardGradients = [
    [Color(0xFF7C3AED), Color(0xFF9F67F5)], // violet  — Mahasiswa
    [Color(0xFF2563EB), Color(0xFF60A5FA)], // blue    — Dosen
    [Color(0xFF059669), Color(0xFF34D399)], // green   — Mahasiswa Aktif
    [Color(0xFFD97706), Color(0xFFFBBF24)], // amber   — Profile
  ];
}
