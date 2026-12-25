import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/core/widgets/cafe_card.dart';
import 'package:spot_wfc/core/widgets/empty_state_view.dart';
import 'package:spot_wfc/core/widgets/selectable_chip.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';
import 'package:spot_wfc/features/explore/presentation/screens/cafe_detail_screen.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/city_picker_bottom_sheet.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/explore_map_view.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/filter_bottom_sheet.dart';

/// Full Phase 2 Explore screen with location selector, search bar, advanced
/// filter modal, quick-filter chips, List/Map toggle FAB, and detail routing
/// (PRD Section 4.2).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(cafeFilterProvider).searchQuery;
    _searchController = TextEditingController(text: initialQuery);
    if (ref.read(userLocationProvider).isGps) {
      Future.microtask(
        () => ref.read(userLocationProvider.notifier).requestGpsLocation(),
      );
    }
  }

  Future<void> _handleRefresh() async {
    if (ref.read(userLocationProvider).isGps) {
      await ref.read(userLocationProvider.notifier).requestGpsLocation();
    }
    if (!mounted) {
      return;
    }
    ref.invalidate(nearbyCafesProvider);
    await ref.read(nearbyCafesProvider.future);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCityPicker() async {
    final selectedPreset = await showCityPickerBottomSheet(context);
    if (selectedPreset == null || !mounted) {
      return;
    }
    ref.read(selectedMapCafeIdProvider.notifier).state = null;
    await ref.read(userLocationProvider.notifier).selectCity(selectedPreset);
  }

  Future<void> _openFilterSheet() async {
    final current = ref.read(cafeFilterProvider);
    final applied = await showFilterBottomSheet(
      context,
      initialFilter: current,
    );
    if (applied == null || !mounted) {
      return;
    }
    ref.read(selectedMapCafeIdProvider.notifier).state = null;
    ref.read(cafeFilterProvider.notifier).applyFilter(applied);
  }

  void _resetAllFilters() {
    _searchController.clear();
    ref.read(selectedMapCafeIdProvider.notifier).state = null;
    ref.read(cafeFilterProvider.notifier).reset();
  }

  void _openCafeDetail(Cafe cafe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CafeDetailScreen(cafe: cafe)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(userLocationProvider);
    final filter = ref.watch(cafeFilterProvider);
    final viewMode = ref.watch(exploreViewModeProvider);
    final cafesAsync = ref.watch(nearbyCafesProvider);
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider);
    final advancedCount = filter.activeAdvancedFilterCount;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'SpotWFC',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      _LocationChipButton(
                        label: location.displayLabel,
                        isGps: location.isGps,
                        onTap: _openCityPicker,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            ref
                                .read(cafeFilterProvider.notifier)
                                .setSearchQuery(value);
                          },
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Cari nama kafe atau jalan...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.textMuted,
                            ),
                            suffixIcon: filter.searchQuery.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Hapus pencarian',
                                    onPressed: () {
                                      _searchController.clear();
                                      ref
                                          .read(cafeFilterProvider.notifier)
                                          .setSearchQuery('');
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  )
                                : null,
                            filled: true,
                            fillColor: AppColors.background,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _AdvancedFilterButton(
                        activeCount: advancedCount,
                        onPressed: _openFilterSheet,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              color: AppColors.surface,
              child: _QuickFilterRow(filter: filter),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: cafesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => EmptyStateView(
                  icon: Icons.wifi_off_rounded,
                  title: 'Gagal memuat daftar spot',
                  description:
                      'Terjadi kendala saat mengambil data kafe di sekitarmu.',
                  actionLabel: 'Coba Lagi',
                  onAction: () => ref.invalidate(nearbyCafesProvider),
                ),
                data: (cafes) {
                  if (cafes.isEmpty) {
                    final isUnseededCity =
                        !filter.hasAnyFilter &&
                        !location.isGps &&
                        location.city != CityPresets.purwokerto.name;

                    if (isUnseededCity) {
                      return EmptyStateView(
                        icon: Icons.location_city_rounded,
                        title: 'Area ${location.label} belum tersedia',
                        description:
                            'Saat ini data pilot MVP tersedia lengkap di '
                            'Purwokerto. Kamu bisa kembali ke Purwokerto atau '
                            'mengusulkan kotamu.',
                        actionLabel: 'Kembali ke Purwokerto',
                        onAction: () => ref
                            .read(userLocationProvider.notifier)
                            .selectCity(CityPresets.purwokerto),
                      );
                    }

                    return EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'Belum ada spot yang cocok',
                      description:
                          'Coba longgarkan filter WFC atau reset semua kriteria '
                          'pencarian.',
                      actionLabel: 'Reset Filter',
                      onAction: _resetAllFilters,
                    );
                  }

                  if (viewMode == ExploreViewMode.map) {
                    return ExploreMapView(
                      cafes: cafes,
                      userLocation: location,
                      onOpenDetail: _openCafeDetail,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _handleRefresh,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
                      itemCount: cafes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final cafe = cafes[index];
                        return CafeCard(
                          cafe: cafe,
                          isBookmarked: bookmarkedIds.contains(cafe.id),
                          onTap: () => _openCafeDetail(cafe),
                          onToggleBookmark: () => ref
                              .read(bookmarkedIdsProvider.notifier)
                              .toggleCafe(cafe),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'explore-view-mode-fab',
        backgroundColor: AppColors.textPrimary,
        foregroundColor: Colors.white,
        onPressed: () {
          final nextMode = viewMode == ExploreViewMode.list
              ? ExploreViewMode.map
              : ExploreViewMode.list;
          if (nextMode == ExploreViewMode.list) {
            ref.read(selectedMapCafeIdProvider.notifier).state = null;
          }
          ref.read(exploreViewModeProvider.notifier).state = nextMode;
        },
        icon: Icon(
          viewMode == ExploreViewMode.list
              ? Icons.map_rounded
              : Icons.view_list_rounded,
        ),
        label: Text(
          viewMode == ExploreViewMode.list ? 'Lihat Peta' : 'Lihat Daftar',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _LocationChipButton extends StatelessWidget {
  const _LocationChipButton({
    required this.label,
    required this.isGps,
    required this.onTap,
  });

  final String label;
  final bool isGps;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isGps ? Icons.my_location_rounded : Icons.location_on_rounded,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdvancedFilterButton extends StatelessWidget {
  const _AdvancedFilterButton({
    required this.activeCount,
    required this.onPressed,
  });

  final int activeCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isActive = activeCount > 0;
    return Semantics(
      button: true,
      label: isActive
          ? 'Filter lanjutan, $activeCount aktif'
          : 'Filter lanjutan',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: isActive ? AppColors.primarySoft : AppColors.background,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isActive ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  color: isActive ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (isActive)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$activeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickFilterRow extends ConsumerWidget {
  const _QuickFilterRow({required this.filter});

  final CafeFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cafeFilterProvider.notifier);

    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        children: [
          SelectableChip(
            label: 'Buka Sekarang',
            icon: Icons.schedule_rounded,
            selected: filter.openNowOnly,
            onTap: notifier.toggleOpenNow,
          ),
          const SizedBox(width: 8),
          SelectableChip(
            label: 'Colokan Banyak',
            icon: Icons.power_rounded,
            selected: filter.outletStatus == OutletStatus.banyak,
            onTap: notifier.toggleHighOutlets,
          ),
          const SizedBox(width: 8),
          SelectableChip(
            label: 'Wi-Fi Kencang',
            icon: Icons.wifi_rounded,
            selected: filter.wifiSpeed == WifiSpeed.kencang,
            onTap: notifier.toggleFastWifi,
          ),
          const SizedBox(width: 8),
          SelectableChip(
            label: 'Tenang',
            icon: Icons.graphic_eq_rounded,
            selected: filter.noiseLevel == NoiseLevel.tenang,
            onTap: notifier.toggleQuietNoise,
          ),
          const SizedBox(width: 8),
          SelectableChip(
            label: 'Under 25rb',
            icon: Icons.payments_outlined,
            selected: filter.maxPrice == CafeFilter.quickUnder25kPrice,
            onTap: notifier.toggleUnder25k,
          ),
        ],
      ),
    );
  }
}
