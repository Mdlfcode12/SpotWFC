import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Material 3 iOS Liquid Glass light & dark theme configuration for SpotWFC
/// (PRD Section 5.2: Plus Jakarta Sans headings, DM Sans body text).
abstract final class AppTheme {
  static final ThemeData lightTheme = _buildTheme(isDark: false);

  static final ThemeData darkTheme = _buildTheme(isDark: true);

  static ThemeData _buildTheme({required bool isDark}) {
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final onPrimary = isDark ? AppColors.darkBackground : Colors.white;
    final secondary = isDark ? AppColors.darkSecondary : AppColors.secondary;
    final onSecondary = isDark ? AppColors.darkBackground : Colors.white;
    final scaffoldBg = isDark ? AppColors.darkBackground : AppColors.background;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final glassStrong = isDark
        ? AppColors.darkGlassSurfaceStrong
        : AppColors.glassWhiteStrong;
    final glassFill = isDark
        ? AppColors.darkGlassSurface
        : AppColors.glassWhite;
    final glassBorder = isDark
        ? AppColors.darkGlassBorder
        : AppColors.glassBorder;
    final borderSubtle = isDark
        ? AppColors.darkGlassBorderSubtle
        : AppColors.glassBorderSubtle;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.textMuted;
    final error = isDark
        ? AppColors.darkClosedForeground
        : AppColors.closedForeground;
    final shadow = isDark ? AppColors.darkGlassShadow : AppColors.glassShadow;

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: isDark
          ? AppColors.darkPrimarySoft
          : AppColors.primarySoft,
      onPrimaryContainer: isDark
          ? AppColors.darkTextPrimary
          : AppColors.primaryDark,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: isDark
          ? AppColors.darkSecondarySoft
          : AppColors.secondarySoft,
      onSecondaryContainer: isDark
          ? AppColors.darkSecondary
          : AppColors.secondary,
      error: error,
      onError: isDark ? AppColors.darkBackground : Colors.white,
      surface: surface,
      onSurface: textPrimary,
    );

    const pillShape = StadiumBorder();
    final headingStyle = GoogleFonts.plusJakartaSans(
      color: textPrimary,
      fontWeight: FontWeight.w800,
    );
    final bodyStyle = GoogleFonts.dmSans(color: textSecondary);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      fontFamily: GoogleFonts.dmSans().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        centerTitle: false,
        titleTextStyle: headingStyle.copyWith(
          fontSize: 20,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: glassStrong,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: glassBorder, width: 1.2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: glassFill,
        indicatorColor: isDark
            ? AppColors.darkPrimarySoft
            : AppColors.primarySoft,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? primary : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(color: isSelected ? primary : textSecondary);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 2,
          shadowColor: primary.withValues(alpha: 0.28),
          shape: pillShape,
          textStyle: GoogleFonts.dmSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: glassFill,
          foregroundColor: textPrimary,
          side: BorderSide(color: borderSubtle, width: 1.1),
          shape: pillShape,
          textStyle: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          shape: pillShape,
          textStyle: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glassStrong,
        hintStyle: GoogleFonts.dmSans(color: textMuted, fontSize: 14),
        labelStyle: GoogleFonts.dmSans(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: error, width: 1.6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: glassStrong,
        elevation: 8,
        shadowColor: shadow,
        titleTextStyle: headingStyle.copyWith(fontSize: 18),
        contentTextStyle: bodyStyle.copyWith(fontSize: 14, height: 1.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: glassBorder, width: 1.2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.glassDarkSurface,
        contentTextStyle: GoogleFonts.dmSans(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark
                ? AppColors.darkGlassBorder
                : AppColors.glassDarkBorder,
          ),
        ),
        elevation: 4,
      ),
      dividerTheme: DividerThemeData(
        color: borderSubtle,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineSmall: headingStyle.copyWith(fontSize: 22, letterSpacing: -0.5),
        titleMedium: headingStyle.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleSmall: headingStyle.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        bodyMedium: bodyStyle.copyWith(fontSize: 14, height: 1.42),
        bodySmall: bodyStyle.copyWith(
          color: textMuted,
          fontSize: 12,
          height: 1.35,
        ),
        labelMedium: GoogleFonts.dmSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
    );
  }
}
