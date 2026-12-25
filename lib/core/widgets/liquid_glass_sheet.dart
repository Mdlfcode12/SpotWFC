import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Translucent modal scrim color tuned for Liquid Glass bottom sheets.
const Color liquidGlassBarrierColor = Color(0x450B1D19);

/// Shared iOS Liquid Glass modal bottom sheet container with top blur,
/// luminous specular top border, and centered capsule drag handle.
class LiquidGlassSheet extends StatelessWidget {
  const LiquidGlassSheet({
    super.key,
    required this.child,
    this.maxHeightFactor = 0.85,
    this.padding,
    this.blurSigma = 24,
  });

  final Widget child;
  final double maxHeightFactor;
  final EdgeInsetsGeometry? padding;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    const topRadius = BorderRadius.vertical(top: Radius.circular(30));
    final innerPadding = padding;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
      ),
      child: ClipRRect(
        borderRadius: topRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: topRadius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xE8FFFFFF), Color(0xD8F2F7F9)],
              ),
              border: Border(
                top: BorderSide(color: AppColors.glassBorder, width: 1.4),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Flexible(
                    child: innerPadding != null
                        ? Padding(padding: innerPadding, child: child)
                        : child,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
