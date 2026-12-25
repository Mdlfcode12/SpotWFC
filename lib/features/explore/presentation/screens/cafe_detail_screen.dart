import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/services/external_map_launcher.dart';
import 'package:spot_wfc/core/services/spot_share_service.dart';
import 'package:spot_wfc/core/utils/currency_formatter.dart';
import 'package:spot_wfc/core/utils/opening_hours_helper.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_background.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/core/widgets/wfc_metric_badge.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/cafe_detail_header.dart';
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
    final summary = UrlSpotShareService.buildShareMessage(
      cafe: cafe,
      mapsUri: uri,
    );

    final launched = await ref
        .read(spotShareServiceProvider)
        .shareToWhatsApp(summary);
    if (launched || !mounted) {
      return;
    }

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
    final tileStyle = ref.watch(mapTileStyleProvider);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primarySoft = isDark
        ? AppColors.darkPrimarySoft
        : AppColors.primarySoft;
    final secondary = isDark ? AppColors.darkSecondary : AppColors.secondary;
    final secondarySoft = isDark
        ? AppColors.darkSecondarySoft
        : AppColors.secondarySoft;
    final goodFg = isDark
        ? AppColors.darkGoodForeground
        : AppColors.goodForeground;
    final goodBg = isDark
        ? AppColors.darkGoodBackground
        : AppColors.goodBackground;
    final closedFg = isDark
        ? AppColors.darkClosedForeground
        : AppColors.closedForeground;
    final closedBg = isDark
        ? AppColors.darkClosedBackground
        : AppColors.closedBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.textMuted;
    final glassRim = isDark
        ? AppColors.darkGlassBorder
        : Colors.white.withValues(alpha: 0.88);
    final slideCount = cafe.photos.isNotEmpty ? cafe.photos.length : 3;

    return LiquidGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: CafeDetailPhotoHeader(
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
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 118),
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
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: primarySoft.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: glassRim),
                        ),
                        child: Text(
                          cafe.formattedDistance,
                          style: TextStyle(
                            color: primary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppColors.tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.place_outlined, size: 16, color: textMuted),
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
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: (isOpen ? goodBg : closedBg).withValues(
                            alpha: 0.92,
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: glassRim),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: isOpen ? goodFg : closedFg,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isOpen ? 'Buka Sekarang' : 'Sedang Tutup',
                              style: TextStyle(
                                color: isOpen ? goodFg : closedFg,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: secondarySoft.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: glassRim),
                        ),
                        child: Text(
                          'Termurah ${CurrencyFormatter.formatRupiah(cafe.minPrice)}',
                          style: TextStyle(
                            color: secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppColors.tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Expandable Weekly Schedule
                  LiquidGlassContainer(
                    enableBlur: false,
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      children: [
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => setState(
                              () => _isHoursExpanded = !_isHoursExpanded,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 18,
                                    color: primary,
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
                                    color: textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_isHoursExpanded) ...[
                          Divider(
                            height: 1,
                            color: isDark
                                ? AppColors.darkGlassBorderSubtle
                                : AppColors.glassBorderSubtle,
                          ),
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
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                                  fontWeight: dayKey == todayKey
                                                      ? FontWeight.w700
                                                      : FontWeight.w400,
                                                  color: dayKey == todayKey
                                                      ? primary
                                                      : textSecondary,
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
                                                ? primary
                                                : textPrimary,
                                            fontFeatures:
                                                AppColors.tabularFigures,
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
                  const SizedBox(height: 22),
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
                  const SizedBox(height: 22),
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
                              color: isDark
                                  ? AppColors.darkSurfaceElevated.withValues(
                                      alpha: 0.9,
                                    )
                                  : Colors.white.withValues(alpha: 0.78),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: glassRim, width: 1.1),
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? AppColors.darkGlassShadow
                                      : const Color(0x0E0C2822),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _facilityIcon(facility),
                                  size: 16,
                                  color: primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  facility.label,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 22),
                  // Static Mini Map
                  Text('Lokasi di Peta', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: glassRim, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? AppColors.darkGlassShadow
                              : AppColors.glassShadow,
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 168,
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
                                    urlTemplate: tileStyle.urlTemplate,
                                    userAgentPackageName: 'com.spotwfc.app',
                                  )
                                else
                                  ColoredBox(
                                    color: isDark
                                        ? AppColors.darkSurfaceElevated
                                        : const Color(0xFFE8ECE9),
                                  ),
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: LatLng(cafe.lat, cafe.lng),
                                      width: 40,
                                      height: 40,
                                      child: Icon(
                                        Icons.location_on_rounded,
                                        color: primary,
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
                                  child: Align(
                                    alignment: Alignment.bottomRight,
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: 12,
                                            sigmaY: 12,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 11,
                                              vertical: 5.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  (isDark
                                                          ? AppColors
                                                                .darkSurfaceElevated
                                                          : Colors.white)
                                                      .withValues(alpha: 0.86),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: glassRim,
                                              ),
                                            ),
                                            child: Text(
                                              'Ketuk untuk rute',
                                              style: TextStyle(
                                                color: primary,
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
                            ),
                          ],
                        ),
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
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: LiquidGlassContainer(
              blurSigma: 22,
              borderRadius: BorderRadius.circular(28),
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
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
                              ? primary
                              : (isDark
                                    ? AppColors.darkGlassBorderSubtle
                                    : AppColors.glassBorderSubtle),
                        ),
                        backgroundColor: isBookmarked
                            ? primarySoft.withValues(alpha: 0.9)
                            : (isDark
                                      ? AppColors.darkSurfaceElevated
                                      : Colors.white)
                                  .withValues(alpha: 0.72),
                        shape: const CircleBorder(),
                      ),
                      onPressed: () => ref
                          .read(bookmarkedIdsProvider.notifier)
                          .toggleCafe(cafe),
                      child: Tooltip(
                        message: isBookmarked
                            ? 'Hapus dari tersimpan'
                            : 'Simpan spot',
                        child: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBookmarked ? primary : textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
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
