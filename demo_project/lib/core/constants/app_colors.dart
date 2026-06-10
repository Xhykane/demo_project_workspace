import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette - Deep Navy + Electric Blue
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF111827);
  static const Color surfaceElevated = Color(0xFF1A2236);
  static const Color cardBackground = Color(0xFF151D2E);
  static const Color border = Color(0xFF1E2D45);

  // Accent Colors
  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color accent = Color(0xFF06B6D4);
  static const Color accentGlow = Color(0xFF67E8F9);

  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF3B82F6),
    Color(0xFF1D4ED8),
  ];
  static const List<Color> accentGradient = [
    Color(0xFF06B6D4),
    Color(0xFF3B82F6),
  ];
  static const List<Color> featuredGradient = [
    Color(0x003B82F6),
    Color(0xFF0A0E1A),
  ];
  static const List<Color> purpleGradient = [
    Color(0xFF8B5CF6),
    Color(0xFF3B82F6),
  ];

  // Text Colors
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF475569);
  static const Color textAccent = Color(0xFF60A5FA);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Category Colors
  static const Map<String, Color> categoryColors = {
    'technology': Color(0xFF3B82F6),
    'business': Color(0xFF10B981),
    'sports': Color(0xFFF59E0B),
    'entertainment': Color(0xFF8B5CF6),
    'health': Color(0xFFEF4444),
    'science': Color(0xFF06B6D4),
    'general': Color(0xFF64748B),
  };
}
