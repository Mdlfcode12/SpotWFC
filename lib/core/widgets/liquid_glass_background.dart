import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Soft atmospheric ambient mesh backdrop behind Liquid Glass screens so
/// frosted surfaces refract delicate mint, sky, and warm champagne hues in
/// Light Mode or deep forest & warm amber glows in Dark Mode.
class LiquidGlassBackground extends StatelessWidget {
  const LiquidGlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: IgnorePointer(child: _AmbientMeshLayer(isDark: isDark)),
        ),
        child,
      ],
    );
  }
}

class _AmbientMeshLayer extends StatelessWidget {
  const _AmbientMeshLayer({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final baseColors = isDark
        ? const [
            AppColors.darkAmbientBaseStart,
            AppColors.darkAmbientBaseMid,
            AppColors.darkAmbientBaseEnd,
          ]
        : const [
            AppColors.ambientBaseStart,
            AppColors.ambientBaseMid,
            AppColors.ambientBaseEnd,
          ];
    final topLeftGlow = isDark
        ? AppColors.darkAmbientEmeraldGlow
        : AppColors.ambientMintGlow;
    final topRightGlow = isDark
        ? AppColors.darkAmbientSkyGlow
        : AppColors.ambientSkyGlow;
    final bottomGlow = isDark
        ? AppColors.darkAmbientAmberGlow
        : AppColors.ambientWarmGlow;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: baseColors,
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -110,
            left: -90,
            width: 320,
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [topLeftGlow, Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: -120,
            width: 340,
            height: 340,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [topRightGlow, Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -60,
            width: 360,
            height: 360,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [bottomGlow, Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
