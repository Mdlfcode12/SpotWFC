import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/utils/currency_formatter.dart';
import 'package:spot_wfc/core/utils/opening_hours_helper.dart';
import 'package:spot_wfc/core/widgets/wfc_metric_badge.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';

/// Interactive OpenStreetMap view with custom cafe pins and a floating Mini
/// Card preview (PRD Section 4.2).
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

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _recenter() {
    _mapController.move(
      LatLng(widget.userLocation.lat, widget.userLocation.lng),
      14,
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
    final selectedId = ref.watch(selectedMapCafeIdProvider);
    final selectedCafe = _findSelectedCafe(selectedId);
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider);
    final center = LatLng(widget.userLocation.lat, widget.userLocation.lng);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 13.5,
            minZoom: 5,
            maxZoom: 18,
            onTap: (_, _) {
              ref.read(selectedMapCafeIdProvider.notifier).state = null;
            },
          ),
          children: [
            if (enableTiles)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.spotwfc.app',
              )
            else
              const ColoredBox(color: Color(0xFFE8ECE9)),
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
                        _mapController.move(LatLng(cafe.lat, cafe.lng), 14.5);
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
          child: FloatingActionButton.small(
            heroTag: 'map-recenter-fab',
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.primary,
            tooltip: 'Pusatkan ke lokasi saya',
            onPressed: _recenter,
            child: const Icon(Icons.my_location_rounded),
          ),
        ),
        if (selectedCafe != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 84,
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
    final background = isSelected ? AppColors.primary : AppColors.surface;
    final foreground = isSelected ? Colors.white : AppColors.primaryDark;
    final borderColor = isSelected ? Colors.white : AppColors.primary;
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
                border: Border.all(color: borderColor, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x28000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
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
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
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
                                ? AppColors.goodForeground
                                : AppColors.closedForeground,
                            fontWeight: FontWeight.w600,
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
                          ? AppColors.primary
                          : AppColors.textPrimary,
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
              const SizedBox(height: 8),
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
    );
  }
}
