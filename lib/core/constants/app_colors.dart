import 'package:flutter/material.dart';

/// Semantic iOS Liquid Glass color palette for SpotWFC.
abstract final class AppColors {
  // Brand & Neutrals
  static const Color primary = Color(0xFF146352);
  static const Color primaryDark = Color(0xFF0E473B);
  static const Color primaryLight = Color(0xFF238570);
  static const Color primarySoft = Color(0xFFDDF3EC);
  static const Color secondary = Color(0xFF964B1F);
  static const Color secondarySoft = Color(0xFFF9EADF);

  static const Color background = Color(0xFFEEF3F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFE6EDF2);
  static const Color border = Color(0xFFD7E2E8);

  static const Color textPrimary = Color(0xFF0E1D19);
  static const Color textSecondary = Color(0xFF42544E);
  static const Color textMuted = Color(0xFF546660);

  // Semantic WFC Metric Colors
  static const Color goodForeground = Color(0xFF0F6B43);
  static const Color goodBackground = Color(0xFFD9F3E7);

  static const Color moderateForeground = Color(0xFF965300);
  static const Color moderateBackground = Color(0xFFFFF0D4);

  static const Color neutralForeground = Color(0xFF455450);
  static const Color neutralBackground = Color(0xFFE7EEF0);

  static const Color closedForeground = Color(0xFFB32626);
  static const Color closedBackground = Color(0xFFFDE6E8);

  // Liquid Glass Tokens
  static const Color glassWhite = Color(0xB8FFFFFF);
  static const Color glassWhiteStrong = Color(0xDCFFFFFF);
  static const Color glassWhiteSoft = Color(0x88FFFFFF);
  static const Color glassBorder = Color(0xCCFFFFFF);
  static const Color glassBorderSubtle = Color(0x70CBD8DE);
  static const Color glassShadow = Color(0x160C2822);
  static const Color glassDarkSurface = Color(0xD610231E);
  static const Color glassDarkBorder = Color(0x4DFFFFFF);

  // Ambient Mesh Backdrop Glow Orbs
  static const Color ambientBaseStart = Color(0xFFEDF4F8);
  static const Color ambientBaseMid = Color(0xFFF5F8FA);
  static const Color ambientBaseEnd = Color(0xFFF4EFE9);
  static const Color ambientMintGlow = Color(0x478DE0C6);
  static const Color ambientSkyGlow = Color(0x42A3D2FA);
  static const Color ambientWarmGlow = Color(0x3DF2CCA8);

  // Placeholder card gradient
  static const Color cardPlaceholderStart = Color(0xFF17443B);
  static const Color cardPlaceholderEnd = Color(0xFF3E786B);
}
