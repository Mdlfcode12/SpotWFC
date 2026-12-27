import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/utils/currency_formatter.dart';
import 'package:spot_wfc/core/utils/opening_hours_helper.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/core/widgets/wfc_metric_badge.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

/// Frosted Liquid Glass summary card for a WFC spot displaying a 16:9 photo
/// header, operational status, minimum price, distance, 3 WFC metric badges,
/// and bookmark toggle (PRD Section 4.3).
///
/// Uses non-blur frosted surfaces throughout so scrolling lists stay smooth
/// at 60fps on mid-range Android devices.
class CafeCard extends StatelessWidget {
  const CafeCard({
    super.key,
    required this.cafe,
    required this.isBookmarked,
    required this.onToggleBookmark,
    this.onTap,
    this.referenceTime,
  });

  final Cafe cafe;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onTap;
  final DateTime? referenceTime;

  @override
  Widget build(BuildContext context) {
    final now = referenceTime ?? DateTime.now();
    final isOpen = OpeningHoursHelper.isOpenNow(
      cafe.openingHours,
      now: now,
      isOpen24Hours: cafe.isOpen24Hours,
    );
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primarySoft = isDark
        ? AppColors.darkPrimarySoft
        : AppColors.primarySoft;

    return Card(
      color: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: LiquidGlassContainer(
        enableBlur: false,
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CafeCardImageHeader(
                  cafe: cafe,
                  isOpen: isOpen,
                  isBookmarked: isBookmarked,
                  onToggleBookmark: onToggleBookmark,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 13, 15, 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              cafe.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: primarySoft.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: primary.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Text(
                              cafe.formattedDistance,
                              style: TextStyle(
                                color: primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppColors.tabularFigures,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cafe.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 11),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          WfcMetricBadge(
                            icon: Icons.power_rounded,
                            label: cafe.outletStatus.shortLabel,
                            tone: _outletTone(cafe.outletStatus),
                          ),
                          WfcMetricBadge(
                            icon: Icons.wifi_rounded,
                            label: cafe.wifiSpeed.shortLabel,
                            tone: _wifiTone(cafe.wifiSpeed),
                          ),
                          WfcMetricBadge(
                            icon: Icons.graphic_eq_rounded,
                            label: cafe.noiseLevel.shortLabel,
                            tone: _noiseTone(cafe.noiseLevel),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static WfcMetricTone _outletTone(OutletStatus status) => switch (status) {
    OutletStatus.banyak => WfcMetricTone.good,
    OutletStatus.terbatas => WfcMetricTone.moderate,
    OutletStatus.tidakAda => WfcMetricTone.neutral,
  };

  static WfcMetricTone _wifiTone(WifiSpeed speed) => switch (speed) {
    WifiSpeed.kencang => WfcMetricTone.good,
    WifiSpeed.standar => WfcMetricTone.moderate,
    WifiSpeed.lemot => WfcMetricTone.neutral,
  };

  static WfcMetricTone _noiseTone(NoiseLevel level) => switch (level) {
    NoiseLevel.tenang => WfcMetricTone.good,
    NoiseLevel.sedang => WfcMetricTone.moderate,
    NoiseLevel.ramai => WfcMetricTone.neutral,
  };
}

class _CafeCardImageHeader extends StatelessWidget {
  const _CafeCardImageHeader({
    required this.cafe,
    required this.isOpen,
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  final Cafe cafe;
  final bool isOpen;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final photoUrl = cafe.photos.isNotEmpty ? cafe.photos.first : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookmarkLabel = isBookmarked
        ? 'Hapus ${cafe.name} dari tersimpan'
        : 'Simpan ${cafe.name}';

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photoUrl != null)
            Image.network(
              photoUrl,
              fit: BoxFit.cover,
              cacheWidth: 720,
              filterQuality: FilterQuality.medium,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                }
                return _PlaceholderBanner(city: cafe.city);
              },
              errorBuilder: (_, _, _) => _PlaceholderBanner(city: cafe.city),
            )
          else
            _PlaceholderBanner(city: cafe.city),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x18000000),
                    Colors.transparent,
                    Color(0x2E091A16),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GlassStatusPill(
                  label: isOpen ? 'Buka' : 'Tutup',
                  foreground: isOpen
                      ? (isDark
                            ? AppColors.darkGoodForeground
                            : AppColors.goodForeground)
                      : (isDark
                            ? AppColors.darkClosedForeground
                            : AppColors.closedForeground),
                  background: isOpen
                      ? (isDark
                                ? AppColors.darkGoodBackground
                                : AppColors.goodBackground)
                            .withValues(alpha: 0.9)
                      : (isDark
                                ? AppColors.darkClosedBackground
                                : AppColors.closedBackground)
                            .withValues(alpha: 0.9),
                  showDot: true,
                ),
                const SizedBox(width: 6),
                _GlassStatusPill(
                  label: CurrencyFormatter.formatCompactPrice(cafe.minPrice),
                  foreground: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                  background:
                      (isDark ? AppColors.darkSurfaceElevated : Colors.white)
                          .withValues(alpha: 0.86),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: LiquidGlassIconButton(
              size: 44,
              enableBlur: false,
              tooltip: bookmarkLabel,
              onPressed: onToggleBookmark,
              iconColor: isBookmarked
                  ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                  : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassStatusPill extends StatelessWidget {
  const _GlassStatusPill({
    required this.label,
    required this.foreground,
    required this.background,
    this.showDot = false,
  });

  final String label;
  final Color foreground;
  final Color background;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark
              ? AppColors.darkGlassBorder
              : Colors.white.withValues(alpha: 0.88),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18091A16),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6.5,
              height: 6.5,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFeatures: AppColors.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderBanner extends StatelessWidget {
  const _PlaceholderBanner({required this.city});

  final String city;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.cardPlaceholderStart,
            AppColors.primaryLight,
            AppColors.cardPlaceholderEnd,
          ],
          stops: [0.0, 0.58, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -36,
            left: -24,
            width: 140,
            height: 140,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.11),
              ),
            ),
          ),
          Positioned(
            bottom: -44,
            right: -18,
            width: 164,
            height: 164,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.ambientWarmGlow.withValues(alpha: 0.22),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.34),
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    Icons.local_cafe_rounded,
                    size: 32,
                    color: Colors.white.withValues(alpha: 0.94),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Spot WFC • $city',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.94),
                    fontSize: 12.5,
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
