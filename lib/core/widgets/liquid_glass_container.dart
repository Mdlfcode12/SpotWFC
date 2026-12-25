import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Reusable iOS Liquid Glass surface with luminous specular rim border,
/// translucent multi-stop gradient, optional [BackdropFilter] blur, and soft
/// ambient depth shadow.
///
/// Set [enableBlur] to `false` on repeating scrolling list cards to preserve
/// smooth 60fps performance on mid-range Android devices.
class LiquidGlassContainer extends StatelessWidget {
  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
    this.padding,
    this.margin,
    this.blurSigma = 18,
    this.enableBlur = true,
    this.isDark = false,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.2,
    this.shape = BoxShape.rectangle,
    this.showShadow = true,
  });

  final Widget child;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurSigma;
  final bool enableBlur;
  final bool isDark;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final BoxShape shape;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final useDark = isDark || Theme.of(context).brightness == Brightness.dark;
    final resolvedBorder =
        borderColor ??
        (useDark
            ? (isDark ? AppColors.glassDarkBorder : AppColors.darkGlassBorder)
            : AppColors.glassBorder);
    final resolvedBorderRadius = shape == BoxShape.circle ? null : borderRadius;

    final activeTint = tintColor;
    final Gradient fillGradient;
    if (activeTint != null) {
      final baseStart = isDark
          ? AppColors.glassDarkSurface
          : useDark
          ? AppColors.darkGlassSurfaceStrong
          : AppColors.glassWhiteStrong;
      final baseEnd = isDark
          ? const Color(0xBD0D1D19)
          : useDark
          ? AppColors.darkGlassSurfaceSoft
          : AppColors.glassWhiteSoft;
      fillGradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.alphaBlend(
            activeTint.withValues(alpha: useDark ? 0.24 : 0.16),
            baseStart,
          ),
          Color.alphaBlend(
            activeTint.withValues(alpha: useDark ? 0.14 : 0.08),
            baseEnd,
          ),
        ],
      );
    } else if (isDark) {
      fillGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.glassDarkSurface, Color(0xC20D1E1A)],
      );
    } else if (useDark) {
      fillGradient = enableBlur
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.darkGlassSurface,
                AppColors.darkGlassSurfaceSoft,
              ],
            )
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.darkGlassSurfaceStrong, Color(0xCC171A20)],
            );
    } else if (enableBlur) {
      fillGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.glassWhite, AppColors.glassWhiteSoft],
      );
    } else {
      fillGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.glassWhiteStrong, Color(0xC4FFFFFF)],
      );
    }

    final innerPadding = padding;
    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: resolvedBorderRadius,
        gradient: fillGradient,
        border: Border.all(color: resolvedBorder, width: borderWidth),
      ),
      child: innerPadding != null
          ? Padding(padding: innerPadding, child: child)
          : child,
    );

    final filtered = enableBlur
        ? BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: decorated,
          )
        : decorated;

    final clipped = shape == BoxShape.circle
        ? ClipOval(child: filtered)
        : ClipRRect(borderRadius: borderRadius, child: filtered);

    if (!showShadow && margin == null) {
      return clipped;
    }

    return Container(
      margin: margin,
      decoration: showShadow
          ? BoxDecoration(
              shape: shape,
              borderRadius: resolvedBorderRadius,
              boxShadow: [
                BoxShadow(
                  color: useDark
                      ? AppColors.darkGlassShadow
                      : AppColors.glassShadow,
                  blurRadius: useDark ? 20 : 22,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: useDark
                      ? Colors.transparent
                      : Colors.white.withValues(alpha: 0.45),
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ],
            )
          : null,
      child: clipped,
    );
  }
}

/// Circular frosted Liquid Glass icon button with optional [BackdropFilter]
/// blur, specular rim, and minimum 44x44dp touch target.
class LiquidGlassIconButton extends StatelessWidget {
  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor,
    this.size = 44,
    this.isDark = false,
    this.blurSigma = 16,
    this.enableBlur = true,
    this.isLoading = false,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final double size;
  final bool isDark;
  final double blurSigma;
  final bool enableBlur;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isInteractive = onPressed != null && !isLoading;
    final useDark = isDark || Theme.of(context).brightness == Brightness.dark;
    final resolvedIconColor =
        iconColor ??
        (useDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    return Semantics(
      button: true,
      enabled: isInteractive,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: LiquidGlassContainer(
          shape: BoxShape.circle,
          isDark: isDark,
          blurSigma: blurSigma,
          enableBlur: enableBlur,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isInteractive ? onPressed : null,
              child: SizedBox(
                width: size,
                height: size,
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: resolvedIconColor,
                          ),
                        )
                      : IconTheme.merge(
                          data: IconThemeData(
                            color: resolvedIconColor,
                            size: 22,
                          ),
                          child: icon,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared frosted Liquid Glass background for `AppBar.flexibleSpace`.
class LiquidGlassAppBarBackground extends StatelessWidget {
  const LiquidGlassAppBarBackground({
    super.key,
    this.alpha = 0.68,
    this.blurSigma = 20,
  });

  final double alpha;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: (isDark ? AppColors.darkSurface : Colors.white).withValues(
              alpha: isDark ? 0.72 : alpha,
            ),
            border: Border(
              bottom: BorderSide(
                color: isDark
                    ? AppColors.darkGlassBorder
                    : Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
