import 'package:flutter/material.dart';

/// Semantic color palette for SpotWFC MVP.
abstract final class AppColors {
  // Brand & Neutrals
  static const Color primary = Color(0xFF1F5C4E);
  static const Color primaryDark = Color(0xFF154036);
  static const Color primarySoft = Color(0xFFE6F2EE);
  static const Color secondary = Color(0xFFB56B3B);
  static const Color secondarySoft = Color(0xFFF8EDE4);

  static const Color background = Color(0xFFF6F5F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFECEAE4);
  static const Color border = Color(0xFFE0DDD5);

  static const Color textPrimary = Color(0xFF1D2421);
  static const Color textSecondary = Color(0xFF5D6762);
  static const Color textMuted = Color(0xFF838E88);

  // Semantic WFC Metric Colors
  static const Color goodForeground = Color(0xFF146C43);
  static const Color goodBackground = Color(0xFFE3F5EC);

  static const Color moderateForeground = Color(0xFF9A5B00);
  static const Color moderateBackground = Color(0xFFFFF3DC);

  static const Color neutralForeground = Color(0xFF525C57);
  static const Color neutralBackground = Color(0xFFECEFE9);

  static const Color closedForeground = Color(0xFFA62D2D);
  static const Color closedBackground = Color(0xFFFDECEC);

  // Placeholder card gradient
  static const Color cardPlaceholderStart = Color(0xFF284B42);
  static const Color cardPlaceholderEnd = Color(0xFF567A6E);
}
