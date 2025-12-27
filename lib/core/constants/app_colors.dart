import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF135BEC);
  static const Color primaryDark = Color(0xFF0D47B8);
  static const Color primaryLight = Color(0xFF4A7FEF);

  // Background Colors
  static const Color backgroundLight = Color(0xFFF6F6F8);
  static const Color backgroundDark = Color(0xFF101622);

  // Surface Colors
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1C2433);

  // Message Bubble Colors
  static const Color messagePrimary = Color(0xFF135BEC);
  static const Color messageSystemLight = Color(0xFFE7EBF3);
  static const Color messageSystemDark = Color(0xFF2A3447);

  // Text Colors
  static const Color textPrimary = Color(0xFF0D121B);
  static const Color textSecondary = Color(0xFF4C669A);
  static const Color textTertiary = Color(0xFF8A9BBD);
  static const Color textWhite = Color(0xFFF8F9FC);
  static const Color textGray = Color(0xFF6B7280);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Border Colors
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFF374151);

  // Icon Colors
  static const Color iconGray = Color(0xFF9CA3AF);
  static const Color iconPrimary = Color(0xFF135BEC);

  // Overlay Colors
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x1A000000);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF0D47B8)],
  );

  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowDark = Color(0x66000000);
  static const Color shadowPrimary = Color(0x4D135BEC);

  // Specific UI Colors
  static const Color onlineIndicator = Color(0xFF10B981);
  static const Color offlineIndicator = Color(0xFF6B7280);
  static const Color recordingPulse = Color(0x33135BEC);

  // Shimmer Colors
  static Color shimmerBase = Colors.grey[300]!;
  static Color shimmerHighlight = Colors.grey[100]!;
  static Color shimmerBaseDark = Colors.grey[700]!;
  static Color shimmerHighlightDark = Colors.grey[600]!;
}
