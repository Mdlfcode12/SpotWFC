import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/utils/currency_formatter.dart';
import 'package:spot_wfc/core/utils/opening_hours_helper.dart';
import 'package:spot_wfc/core/widgets/wfc_metric_badge.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

/// Summary card for a WFC spot displaying a 16:9 photo header, operational
/// status, minimum price, distance, 3 WFC metric badges, and bookmark toggle
/// (PRD Section 4.3).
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

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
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
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          cafe.formattedDistance,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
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
                  const SizedBox(height: 10),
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
              errorBuilder: (_, _, _) => _PlaceholderBanner(city: cafe.city),
            )
          else
            _PlaceholderBanner(city: cafe.city),
          Positioned(
            top: 10,
            left: 10,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusPill(
                  label: isOpen ? 'Buka' : 'Tutup',
                  foreground: isOpen
                      ? AppColors.goodForeground
                      : AppColors.closedForeground,
                  background: isOpen
                      ? AppColors.goodBackground
                      : AppColors.closedBackground,
                ),
                const SizedBox(width: 6),
                _StatusPill(
                  label: CurrencyFormatter.formatCompactPrice(cafe.minPrice),
                  foreground: AppColors.textPrimary,
                  background: AppColors.surface.withValues(alpha: 0.94),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Semantics(
              button: true,
              label: bookmarkLabel,
              child: Material(
                color: AppColors.surface.withValues(alpha: 0.92),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: bookmarkLabel,
                  onPressed: onToggleBookmark,
                  icon: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isBookmarked
                        ? AppColors.primary
                        : AppColors.textPrimary,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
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
            AppColors.cardPlaceholderEnd,
          ],
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_cafe_rounded,
                  size: 38,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
                const SizedBox(height: 6),
                Text(
                  'Spot WFC • $city',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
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
