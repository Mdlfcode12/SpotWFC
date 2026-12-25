import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Soft atmospheric ambient mesh backdrop behind Liquid Glass screens so
/// frosted surfaces refract delicate mint, sky, and warm champagne hues
/// without incurring runtime blur cost.
class LiquidGlassBackground extends StatelessWidget {
  const LiquidGlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(child: IgnorePointer(child: _AmbientMeshLayer())),
        child,
      ],
    );
  }
}

class _AmbientMeshLayer extends StatelessWidget {
  const _AmbientMeshLayer();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.ambientBaseStart,
            AppColors.ambientBaseMid,
            AppColors.ambientBaseEnd,
          ],
          stops: [0.0, 0.52, 1.0],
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
                  colors: [AppColors.ambientMintGlow, Colors.transparent],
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
                  colors: [AppColors.ambientSkyGlow, Colors.transparent],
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
                  colors: [AppColors.ambientWarmGlow, Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
