import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/services/external_map_launcher.dart';
import 'package:spot_wfc/core/utils/currency_formatter.dart';
import 'package:spot_wfc/core/utils/opening_hours_helper.dart';
import 'package:spot_wfc/core/widgets/wfc_metric_badge.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/report_cafe_bottom_sheet.dart';

/// Detail screen for a single WFC cafe spot (PRD Section 4.2).
class CafeDetailScreen extends ConsumerStatefulWidget {
  const CafeDetailScreen({super.key, required this.cafe, this.referenceTime});

  final Cafe cafe;
  final DateTime? referenceTime;

  @override
  ConsumerState<CafeDetailScreen> createState() => _CafeDetailScreenState();
}

class _CafeDetailScreenState extends ConsumerState<CafeDetailScreen> {
  static const List<(String key, String label)> _weekDays = [
    ('senin', 'Senin'),
    ('selasa', 'Selasa'),
    ('rabu', 'Rabu'),
    ('kamis', 'Kamis'),
    ('jumat', 'Jumat'),
    ('sabtu', 'Sabtu'),
    ('minggu', 'Minggu'),
  ];

  late final PageController _pageController;
  int _currentSlide = 0;
  bool _isHoursExpanded = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openRoute() async {
    final cafe = widget.cafe;
    final opened = await ref
        .read(externalMapLauncherProvider)
        .openGoogleMaps(
          lat: cafe.lat,
          lng: cafe.lng,
          googleMapsUrl: cafe.googleMapsUrl,
        );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak bisa membuka Google Maps di perangkat ini. Pastikan aplikasi '
            'peta atau browser tersedia.',
          ),
        ),
      );
    }
  }

  Future<void> _shareSpot() async {
    final cafe = widget.cafe;
    final uri = UrlExternalMapLauncher.buildGoogleMapsUri(
      lat: cafe.lat,
      lng: cafe.lng,
      googleMapsUrl: cafe.googleMapsUrl,
    );
    final summary =
        '${cafe.name} (${cafe.city})\n'
        '${cafe.outletStatus.shortLabel} • ${cafe.wifiSpeed.shortLabel} • '
        '${cafe.noiseLevel.shortLabel}\n'
        '${CurrencyFormatter.formatCompactPrice(cafe.minPrice)}\n'
        '$uri';

    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Info spot & tautan peta disalin!')),
    );
  }

  Future<void> _openReportSheet() async {
    final submitted = await showReportCafeBottomSheet(
      context,
      cafeId: widget.cafe.id,
      cafeName: widget.cafe.name,
    );
    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Terima kasih! Laporanmu sudah kami catat untuk ditinjau.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cafe = widget.cafe;
    final now = widget.referenceTime ?? DateTime.now();
    final isOpen = OpeningHoursHelper.isOpenNow(
      cafe.openingHours,
      now: now,
      isOpen24Hours: cafe.isOpen24Hours,
    );
    final todayLabel = OpeningHoursHelper.todayHoursLabel(
      cafe.openingHours,
      now: now,
      isOpen24Hours: cafe.isOpen24Hours,
    );
    final todayKey = OpeningHoursHelper.dayKeyForWeekday(now.weekday);
    final isBookmarked = ref.watch(bookmarkedIdsProvider).contains(cafe.id);
    final enableTiles = ref.watch(enableMapTilesProvider);
    final textTheme = Theme.of(context).textTheme;
    final slideCount = cafe.photos.isNotEmpty ? cafe.photos.length : 3;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _PhotoCarouselHeader(
              cafe: cafe,
              pageController: _pageController,
              slideCount: slideCount,
              currentSlide: _currentSlide,
              onPageChanged: (index) => setState(() => _currentSlide = index),
              onBack: () => Navigator.of(context).maybePop(),
              onShare: _shareSpot,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            sliver: SliverList.list(
              children: [
                // Primary Info Block
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(cafe.name, style: textTheme.headlineSmall),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        cafe.formattedDistance,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(cafe.address, style: textTheme.bodyMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isOpen
                            ? AppColors.goodBackground
                            : AppColors.closedBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isOpen ? 'Buka Sekarang' : 'Sedang Tutup',
                        style: TextStyle(
                          color: isOpen
                              ? AppColors.goodForeground
                              : AppColors.closedForeground,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Termurah ${CurrencyFormatter.formatRupiah(cafe.minPrice)}',
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Expandable Weekly Schedule
                Card(
                  child: Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(
                          () => _isHoursExpanded = !_isHoursExpanded,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Hari ini: $todayLabel',
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              Icon(
                                _isHoursExpanded
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_isHoursExpanded) ...[
                        const Divider(height: 1, color: AppColors.border),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          child: Column(
                            children: [
                              for (final (dayKey, dayLabel) in _weekDays)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          dayLabel,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontWeight: dayKey == todayKey
                                                ? FontWeight.w700
                                                : FontWeight.w400,
                                            color: dayKey == todayKey
                                                ? AppColors.primary
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatDaySchedule(
                                          cafe.openingHours[dayKey],
                                          isOpen24Hours: cafe.isOpen24Hours,
                                        ),
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: dayKey == todayKey
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                          color: dayKey == todayKey
                                              ? AppColors.primary
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // WFC Metric Grid
                Text('Metrik Teknis WFC', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: WfcMetricBadge(
                        icon: Icons.power_rounded,
                        title: 'Colokan',
                        label: cafe.outletStatus.label,
                        tone: switch (cafe.outletStatus) {
                          OutletStatus.banyak => WfcMetricTone.good,
                          OutletStatus.terbatas => WfcMetricTone.moderate,
                          OutletStatus.tidakAda => WfcMetricTone.neutral,
                        },
                        expanded: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: WfcMetricBadge(
                        icon: Icons.wifi_rounded,
                        title: 'Wi-Fi',
                        label: cafe.wifiSpeed.label,
                        tone: switch (cafe.wifiSpeed) {
                          WifiSpeed.kencang => WfcMetricTone.good,
                          WifiSpeed.standar => WfcMetricTone.moderate,
                          WifiSpeed.lemot => WfcMetricTone.neutral,
                        },
                        expanded: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: WfcMetricBadge(
                        icon: Icons.graphic_eq_rounded,
                        title: 'Suasana',
                        label: cafe.noiseLevel.label,
                        tone: switch (cafe.noiseLevel) {
                          NoiseLevel.tenang => WfcMetricTone.good,
                          NoiseLevel.sedang => WfcMetricTone.moderate,
                          NoiseLevel.ramai => WfcMetricTone.neutral,
                        },
                        expanded: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Facilities
                Text('Fasilitas Pendukung', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                if (cafe.facilities.isEmpty)
                  Text(
                    'Belum ada fasilitas tambahan yang tercatat.',
                    style: textTheme.bodyMedium,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final facility in cafe.facilities)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _facilityIcon(facility),
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                facility.label,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 20),
                // Static Mini Map
                Text('Lokasi di Peta', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 164,
                    child: Stack(
                      children: [
                        FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(cafe.lat, cafe.lng),
                            initialZoom: 15,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none,
                            ),
                          ),
                          children: [
                            if (enableTiles)
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.spotwfc.app',
                              )
                            else
                              const ColoredBox(color: Color(0xFFE8ECE9)),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(cafe.lat, cafe.lng),
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_on_rounded,
                                    color: AppColors.primary,
                                    size: 36,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Positioned.fill(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _openRoute,
                              child: const Align(
                                alignment: Alignment.bottomRight,
                                child: Padding(
                                  padding: EdgeInsets.all(10),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(999),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      child: Text(
                                        'Ketuk untuk rute',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: _openReportSheet,
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: const Text(
                      'Ada info yang berubah? Laporkan di sini',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 50,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    side: BorderSide(
                      color: isBookmarked
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                    backgroundColor: isBookmarked
                        ? AppColors.primarySoft
                        : AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () =>
                      ref.read(bookmarkedIdsProvider.notifier).toggleCafe(cafe),
                  child: Tooltip(
                    message: isBookmarked
                        ? 'Hapus dari tersimpan'
                        : 'Simpan spot',
                    child: Icon(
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
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _openRoute,
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text('Rute via Google Maps'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDaySchedule(String? raw, {required bool isOpen24Hours}) {
    if (isOpen24Hours) {
      return 'Buka 24 Jam';
    }
    if (raw == null || raw.trim().isEmpty) {
      return '-';
    }
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'tutup' || normalized == 'closed') {
      return 'Tutup';
    }
    if (normalized == '00:00-24:00' || normalized == '24 jam') {
      return 'Buka 24 Jam';
    }
    return raw.trim().replaceAll('-', ' - ');
  }

  static IconData _facilityIcon(FacilityType type) => switch (type) {
    FacilityType.acIndoor => Icons.ac_unit_rounded,
    FacilityType.musala => Icons.mosque_rounded,
    FacilityType.parkirMobil => Icons.local_parking_rounded,
    FacilityType.smokingArea => Icons.smoking_rooms_rounded,
    FacilityType.open24h => Icons.all_inclusive_rounded,
  };
}

class _PhotoCarouselHeader extends StatelessWidget {
  const _PhotoCarouselHeader({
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
      height: 260,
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
                  errorBuilder: (_, _, _) =>
                      _DetailPlaceholderSlide(cafe: cafe, index: index),
                );
              }
              return _DetailPlaceholderSlide(cafe: cafe, index: index);
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 12,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _FloatingCircleButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Kembali',
                  onPressed: onBack,
                ),
                _FloatingCircleButton(
                  icon: Icons.share_rounded,
                  tooltip: 'Bagikan spot',
                  onPressed: onShare,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slideCount; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: i == currentSlide ? 20 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == currentSlide
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(999),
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

class _FloatingCircleButton extends StatelessWidget {
  const _FloatingCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.textPrimary),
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
        const [AppColors.cardPlaceholderStart, AppColors.cardPlaceholderEnd],
      ),
      1 => (
        Icons.power_rounded,
        cafe.outletStatus.label,
        const [Color(0xFF214E46), Color(0xFF3E7A6E)],
      ),
      _ => (
        Icons.wifi_rounded,
        cafe.wifiSpeed.label,
        const [Color(0xFF493E33), Color(0xFF8C6242)],
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 46, color: Colors.white.withValues(alpha: 0.9)),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
