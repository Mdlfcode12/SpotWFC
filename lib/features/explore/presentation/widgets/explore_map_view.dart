import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/utils/currency_formatter.dart';
import 'package:spot_wfc/core/utils/opening_hours_helper.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/core/widgets/wfc_metric_badge.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

/// Interactive OpenStreetMap view with custom cafe pins, GPS accuracy ring,
/// tile style switcher, and floating Mini Card preview (PRD Section 4.2).
class ExploreMapView extends ConsumerStatefulWidget {
  const ExploreMapView({
    super.key,
    required this.cafes,
    required this.userLocation,
    required this.onOpenDetail,
  });

  final List<Cafe> cafes;
  final UserLocation userLocation;
  final ValueChanged<Cafe> onOpenDetail;

  @override
  ConsumerState<ExploreMapView> createState() => _ExploreMapViewState();
}

class _ExploreMapViewState extends ConsumerState<ExploreMapView> {
  late final MapController _mapController;
  bool _isRefreshingGps = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void didUpdateWidget(covariant ExploreMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userLocation.lat != widget.userLocation.lat ||
        oldWidget.userLocation.lng != widget.userLocation.lng) {
      _mapController.move(
        LatLng(widget.userLocation.lat, widget.userLocation.lng),
        15,
      );
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _refreshAndRecenter() async {
    setState(() => _isRefreshingGps = true);
    final result = await ref
        .read(userLocationProvider.notifier)
        .requestGpsLocation();
    if (!mounted) {
      return;
    }
    setState(() => _isRefreshingGps = false);

    final updated = result.location;
    if (result.isGranted && updated != null) {
      _mapController.move(LatLng(updated.lat, updated.lng), 15);
      final feedback =
          result.message ?? 'Lokasi diperbarui (${updated.displayLabel}).';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(feedback)));
      return;
    }

    _mapController.move(
      LatLng(widget.userLocation.lat, widget.userLocation.lng),
      14,
    );
    final message = result.message;
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _toggleMapStyle() {
    final current = ref.read(mapTileStyleProvider);
    final next = current == MapTileStyle.voyager
        ? MapTileStyle.osmStandard
        : MapTileStyle.voyager;
    ref.read(mapTileStyleProvider.notifier).state = next;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tampilan peta: ${next.label}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Cafe? _findSelectedCafe(String? selectedId) {
    if (selectedId == null) {
      return null;
    }
    for (final cafe in widget.cafes) {
      if (cafe.id == selectedId) {
        return cafe;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final enableTiles = ref.watch(enableMapTilesProvider);
    final tileStyle = ref.watch(mapTileStyleProvider);
    final selectedId = ref.watch(selectedMapCafeIdProvider);
    final selectedCafe = _findSelectedCafe(selectedId);
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider);
    final center = LatLng(widget.userLocation.lat, widget.userLocation.lng);
    final accuracy = widget.userLocation.accuracyMeters;
    final showAccuracyCircle =
        widget.userLocation.isGps && accuracy != null && accuracy > 0;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: widget.userLocation.isGps ? 15 : 13.5,
            minZoom: 5,
            maxZoom: 18,
            onTap: (_, _) {
              ref.read(selectedMapCafeIdProvider.notifier).state = null;
            },
          ),
          children: [
            if (enableTiles)
              TileLayer(
                urlTemplate: tileStyle.urlTemplate,
                userAgentPackageName: 'com.spotwfc.app',
              )
            else
              const ColoredBox(color: Color(0xFFE8ECE9)),
            if (showAccuracyCircle)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: center,
                    radius: accuracy.clamp(15, 300),
                    useRadiusInMeter: true,
                    color: const Color(0x221A73E8),
                    borderColor: const Color(0x661A73E8),
                    borderStrokeWidth: 1.5,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: center,
                  width: 28,
                  height: 28,
                  child: const _UserLocationMarker(),
                ),
                for (final cafe in widget.cafes)
                  Marker(
                    key: ValueKey('map-pin-${cafe.id}'),
                    point: LatLng(cafe.lat, cafe.lng),
                    width: selectedCafe?.id == cafe.id ? 108 : 96,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: _CafeMapPin(
                      cafe: cafe,
                      isSelected: selectedCafe?.id == cafe.id,
                      onTap: () {
                        ref.read(selectedMapCafeIdProvider.notifier).state =
                            cafe.id;
                        _mapController.move(LatLng(cafe.lat, cafe.lng), 15);
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LiquidGlassIconButton(
                size: 44,
                blurSigma: 18,
                tooltip: 'Perbarui & pusatkan lokasi GPS',
                iconColor: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkPrimary
                    : AppColors.primary,
                isLoading: _isRefreshingGps,
                onPressed: _refreshAndRecenter,
                icon: const Icon(Icons.my_location_rounded),
              ),
              const SizedBox(height: 10),
              LiquidGlassIconButton(
                size: 44,
                blurSigma: 18,
                tooltip: 'Ganti gaya peta (${tileStyle.label})',
                onPressed: _toggleMapStyle,
                icon: const Icon(Icons.layers_outlined),
              ),
            ],
          ),
        ),
        if (selectedCafe != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 146,
            child: _MapMiniCafeCard(
              cafe: selectedCafe,
              isBookmarked: bookmarkedIds.contains(selectedCafe.id),
              onToggleBookmark: () => ref
                  .read(bookmarkedIdsProvider.notifier)
                  .toggleCafe(selectedCafe),
              onTap: () => widget.onOpenDetail(selectedCafe),
              onClose: () =>
                  ref.read(selectedMapCafeIdProvider.notifier).state = null,
            ),
          ),
      ],
    );
  }
}

class _UserLocationMarker extends StatelessWidget {
  const _UserLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: const Color(0xFF1A73E8),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
        ),
      ),
    );
  }
}

class _CafeMapPin extends StatelessWidget {
  const _CafeMapPin({
    required this.cafe,
    required this.isSelected,
    required this.onTap,
  });

  final Cafe cafe;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = isSelected
        ? AppColors.primary
        : Colors.white.withValues(alpha: 0.90);
    final foreground = isSelected ? Colors.white : AppColors.primaryDark;
    final borderColor = isSelected
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.primary.withValues(alpha: 0.72);
    final priceLabel = cafe.minPrice >= 1000
        ? '${cafe.minPrice ~/ 1000}rb'
        : CurrencyFormatter.formatRupiah(cafe.minPrice);

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${cafe.name}, mulai $priceLabel',
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: borderColor, width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.35)
                        : const Color(0x240B201C),
                    blurRadius: isSelected ? 10 : 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_cafe_rounded, size: 12, color: foreground),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      priceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppColors.tabularFigures,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -4),
              child: Icon(
                Icons.arrow_drop_down_rounded,
                size: 16,
                color: isSelected ? AppColors.primary : AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapMiniCafeCard extends StatelessWidget {
  const _MapMiniCafeCard({
    required this.cafe,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onTap,
    required this.onClose,
  });

  final Cafe cafe;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isOpen = OpeningHoursHelper.isOpenNow(
      cafe.openingHours,
      now: DateTime.now(),
      isOpen24Hours: cafe.isOpen24Hours,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;

    return LiquidGlassContainer(
      blurSigma: 20,
      borderRadius: BorderRadius.circular(22),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cafe.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${cafe.formattedDistance} • '
                            '${isOpen ? "Buka" : "Tutup"} • '
                            '${CurrencyFormatter.formatCompactPrice(cafe.minPrice)}',
                            style: textTheme.bodySmall?.copyWith(
                              color: isOpen
                                  ? (isDark
                                        ? AppColors.darkGoodForeground
                                        : AppColors.goodForeground)
                                  : (isDark
                                        ? AppColors.darkClosedForeground
                                        : AppColors.closedForeground),
                              fontWeight: FontWeight.w700,
                              fontFeatures: AppColors.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: isBookmarked
                          ? 'Hapus dari tersimpan'
                          : 'Simpan spot',
                      onPressed: onToggleBookmark,
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isBookmarked
                            ? primary
                            : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Tutup pratinjau',
                      onPressed: onClose,
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    WfcMetricBadge(
                      icon: Icons.power_rounded,
                      label: cafe.outletStatus.shortLabel,
                      tone: switch (cafe.outletStatus) {
                        OutletStatus.banyak => WfcMetricTone.good,
                        OutletStatus.terbatas => WfcMetricTone.moderate,
                        OutletStatus.tidakAda => WfcMetricTone.neutral,
                      },
                    ),
                    WfcMetricBadge(
                      icon: Icons.wifi_rounded,
                      label: cafe.wifiSpeed.shortLabel,
                      tone: switch (cafe.wifiSpeed) {
                        WifiSpeed.kencang => WfcMetricTone.good,
                        WifiSpeed.standar => WfcMetricTone.moderate,
                        WifiSpeed.lemot => WfcMetricTone.neutral,
                      },
                    ),
                    WfcMetricBadge(
                      icon: Icons.graphic_eq_rounded,
                      label: cafe.noiseLevel.shortLabel,
                      tone: switch (cafe.noiseLevel) {
                        NoiseLevel.tenang => WfcMetricTone.good,
                        NoiseLevel.sedang => WfcMetricTone.moderate,
                        NoiseLevel.ramai => WfcMetricTone.neutral,
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
