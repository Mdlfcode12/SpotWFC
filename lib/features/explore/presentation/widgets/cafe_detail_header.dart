import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

/// Photo carousel header for [CafeDetailScreen] with frosted Liquid Glass
/// navigation orbs and a floating pagination capsule.
class CafeDetailPhotoHeader extends StatelessWidget {
  const CafeDetailPhotoHeader({
    super.key,
    required this.cafe,
    required this.pageController,
    required this.slideCount,
    required this.currentSlide,
    required this.onPageChanged,
    required this.onBack,
    required this.onShare,
  });

  final Cafe cafe;
  final PageController pageController;
  final int slideCount;
  final int currentSlide;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: pageController,
            itemCount: slideCount,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              if (cafe.photos.isNotEmpty) {
                return Image.network(
                  cafe.photos[index],
                  fit: BoxFit.cover,
                  cacheWidth: 1080,
                  filterQuality: FilterQuality.medium,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }
                    return _DetailPlaceholderSlide(cafe: cafe, index: index);
                  },
                  errorBuilder: (_, _, _) =>
                      _DetailPlaceholderSlide(cafe: cafe, index: index),
                );
              }
              return _DetailPlaceholderSlide(cafe: cafe, index: index);
            },
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x280A1916),
                    Colors.transparent,
                    Color(0x450B1D19),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 10,
            left: 14,
            right: 14,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                LiquidGlassIconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Kembali',
                  onPressed: onBack,
                ),
                LiquidGlassIconButton(
                  icon: const Icon(Icons.share_rounded),
                  tooltip: 'Bagikan spot',
                  onPressed: onShare,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x420A1A17),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < slideCount; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: i == currentSlide ? 20 : 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i == currentSlide
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.48),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailPlaceholderSlide extends StatelessWidget {
  const _DetailPlaceholderSlide({required this.cafe, required this.index});

  final Cafe cafe;
  final int index;

  @override
  Widget build(BuildContext context) {
    final (icon, subtitle, colors) = switch (index % 3) {
      0 => (
        Icons.local_cafe_rounded,
        'Area Kerja Utama • ${cafe.city}',
        const [
          AppColors.cardPlaceholderStart,
          AppColors.primaryLight,
          AppColors.cardPlaceholderEnd,
        ],
      ),
      1 => (
        Icons.power_rounded,
        cafe.outletStatus.label,
        const [Color(0xFF15423B), Color(0xFF237062), Color(0xFF478F80)],
      ),
      _ => (
        Icons.wifi_rounded,
        cafe.wifiSpeed.label,
        const [Color(0xFF3E3126), Color(0xFF7D563A), Color(0xFFB58057)],
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -40,
            left: -20,
            width: 190,
            height: 190,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -30,
            width: 220,
            height: 220,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.ambientWarmGlow.withValues(alpha: 0.2),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.38),
                      width: 1.4,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 40,
                    color: Colors.white.withValues(alpha: 0.94),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.94),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
