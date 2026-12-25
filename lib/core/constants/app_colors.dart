import 'package:flutter/material.dart';

/// Semantic iOS Liquid Glass color palette for SpotWFC (Warm Neutral Light &
/// Warm Obsidian Dark Mode, PRD Section 5.2).
abstract final class AppColors {
  // Light Brand & Neutrals
  static const Color primary = Color(0xFF1F4E3D);
  static const Color primaryDark = Color(0xFF15382B);
  static const Color primaryLight = Color(0xFF2D6E56);
  static const Color primarySoft = Color(0xFFE3F0EA);
  static const Color secondary = Color(0xFF91511D);
  static const Color secondaryAccent = Color(0xFFC88A4B);
  static const Color secondarySoft = Color(0xFFF8EDE1);

  static const Color background = Color(0xFFF6F5F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFECEAE4);
  static const Color border = Color(0xFFDDD9D0);

  static const Color textPrimary = Color(0xFF131B18);
  static const Color textSecondary = Color(0xFF46544F);
  static const Color textMuted = Color(0xFF566560);

  // Dark Brand & Neutrals (Warm Obsidian #121316)
  static const Color darkBackground = Color(0xFF121316);
  static const Color darkSurface = Color(0xFF1A1D22);
  static const Color darkSurfaceElevated = Color(0xFF23272E);
  static const Color darkBorder = Color(0xFF2E343D);

  static const Color darkPrimary = Color(0xFF52B893);
  static const Color darkPrimarySoft = Color(0xFF1A332A);
  static const Color darkSecondary = Color(0xFFE0A463);
  static const Color darkSecondarySoft = Color(0xFF332619);

  static const Color darkTextPrimary = Color(0xFFF3F5F4);
  static const Color darkTextSecondary = Color(0xFFB4C0BC);
  static const Color darkTextMuted = Color(0xFF94A39E);

  // Semantic WFC Metric Colors (Light)
  static const Color goodForeground = Color(0xFF0F6B43);
  static const Color goodBackground = Color(0xFFD9F3E7);

  static const Color moderateForeground = Color(0xFF965300);
  static const Color moderateBackground = Color(0xFFFFF0D4);

  static const Color neutralForeground = Color(0xFF455450);
  static const Color neutralBackground = Color(0xFFE7EEF0);

  static const Color closedForeground = Color(0xFFB32626);
  static const Color closedBackground = Color(0xFFFDE6E8);

  // Semantic WFC Metric Colors (Dark)
  static const Color darkGoodForeground = Color(0xFF6CE0A9);
  static const Color darkGoodBackground = Color(0xFF143528);

  static const Color darkModerateForeground = Color(0xFFF3BC68);
  static const Color darkModerateBackground = Color(0xFF3A2B14);

  static const Color darkNeutralForeground = Color(0xFFBFCBC7);
  static const Color darkNeutralBackground = Color(0xFF262B33);

  static const Color darkClosedForeground = Color(0xFFFF8F8F);
  static const Color darkClosedBackground = Color(0xFF3A1D20);

  // Liquid Glass Tokens (Light)
  static const Color glassWhite = Color(0xB8FFFFFF);
  static const Color glassWhiteStrong = Color(0xDCFFFFFF);
  static const Color glassWhiteSoft = Color(0x88FFFFFF);
  static const Color glassBorder = Color(0xCCFFFFFF);
  static const Color glassBorderSubtle = Color(0x70C8C3B9);
  static const Color glassShadow = Color(0x160C2822);
  static const Color glassDarkSurface = Color(0xD610231E);
  static const Color glassDarkBorder = Color(0x4DFFFFFF);

  // Liquid Glass Tokens (Dark)
  static const Color darkGlassSurface = Color(0xBA1A1D22);
  static const Color darkGlassSurfaceStrong = Color(0xE01F2329);
  static const Color darkGlassSurfaceSoft = Color(0x9416191D);
  static const Color darkGlassBorder = Color(0x2EFFFFFF);
  static const Color darkGlassBorderSubtle = Color(0x3D4C5562);
  static const Color darkGlassShadow = Color(0x52000000);

  // Ambient Mesh Backdrop Glow Orbs (Light)
  static const Color ambientBaseStart = Color(0xFFF6F5F2);
  static const Color ambientBaseMid = Color(0xFFF4F6F4);
  static const Color ambientBaseEnd = Color(0xFFF3EDE4);
  static const Color ambientMintGlow = Color(0x3F8DE0C6);
  static const Color ambientSkyGlow = Color(0x36A3D2FA);
  static const Color ambientWarmGlow = Color(0x38E8C297);

  // Ambient Mesh Backdrop Glow Orbs (Dark)
  static const Color darkAmbientBaseStart = Color(0xFF121316);
  static const Color darkAmbientBaseMid = Color(0xFF15181C);
  static const Color darkAmbientBaseEnd = Color(0xFF181513);
  static const Color darkAmbientEmeraldGlow = Color(0x2E1F4E3D);
  static const Color darkAmbientSkyGlow = Color(0x242A4C66);
  static const Color darkAmbientAmberGlow = Color(0x26C88A4B);

  // Placeholder card gradient
  static const Color cardPlaceholderStart = Color(0xFF17443B);
  static const Color cardPlaceholderEnd = Color(0xFF3E786B);

  /// Shared tabular-figure font feature for aligned distances & prices.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];
}
