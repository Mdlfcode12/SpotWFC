import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/core/widgets/app_settings_bottom_sheet.dart';
import 'package:spot_wfc/core/widgets/cafe_card.dart';
import 'package:spot_wfc/core/widgets/empty_state_view.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';
import 'package:spot_wfc/features/explore/presentation/screens/cafe_detail_screen.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/city_picker_bottom_sheet.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/explore_header_controls.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/explore_map_view.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/filter_bottom_sheet.dart';

/// Full Explore screen styled with iOS Liquid Glass frosted chrome, floating
/// header, pill filters, dark glass view-mode capsule, and detail routing
/// (PRD Section 4.2).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  static const Duration _refreshCooldown = Duration(seconds: 2);

  late final TextEditingController _searchController;
  Timer? _searchDebounce;
  bool _hasSearchText = false;
  DateTime? _lastRefreshAt;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(cafeFilterProvider).searchQuery;
    _searchController = TextEditingController(text: initialQuery);
    _hasSearchText = initialQuery.isNotEmpty;
    if (ref.read(userLocationProvider).isGps) {
      Future.microtask(() {
        if (!mounted) {
          return;
        }
        ref.read(userLocationProvider.notifier).requestGpsLocation();
      });
    }
  }

  void _onSearchChanged(String value) {
    if (_hasSearchText != value.isNotEmpty) {
      setState(() => _hasSearchText = value.isNotEmpty);
    }
    _searchDebounce?.cancel();
    final delay = ref.read(searchDebounceDurationProvider);
    if (delay <= Duration.zero) {
      ref.read(cafeFilterProvider.notifier).setSearchQuery(value);
      return;
    }
    _searchDebounce = Timer(delay, () {
      if (!mounted) {
        return;
      }
      ref.read(cafeFilterProvider.notifier).setSearchQuery(value);
    });
  }

  void _applySearchImmediately(String value) {
    _searchDebounce?.cancel();
    if (_hasSearchText != value.isNotEmpty) {
      setState(() => _hasSearchText = value.isNotEmpty);
    }
    ref.read(cafeFilterProvider.notifier).setSearchQuery(value);
  }

  Future<void> _handleRefresh() async {
    final now = DateTime.now();
    final last = _lastRefreshAt;
    if (last != null && now.difference(last) < _refreshCooldown) {
      return;
    }
    _lastRefreshAt = now;

    if (ref.read(userLocationProvider).isGps) {
      await ref.read(userLocationProvider.notifier).requestGpsLocation();
    }
    if (!mounted) {
      return;
    }
    ref.invalidate(nearbyCafesStateProvider);
    await ref.read(nearbyCafesStateProvider.future);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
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
    _searchDebounce?.cancel();
    _searchController.clear();
    if (_hasSearchText) {
      setState(() => _hasSearchText = false);
    }
    ref.read(selectedMapCafeIdProvider.notifier).state = null;
    ref.read(cafeFilterProvider.notifier).reset();
  }

  void _openCafeDetail(Cafe cafe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CafeDetailScreen(cafe: cafe)),
    );
  }

  void _toggleViewMode(ExploreViewMode viewMode) {
    final nextMode = viewMode == ExploreViewMode.list
        ? ExploreViewMode.map
        : ExploreViewMode.list;
    if (nextMode == ExploreViewMode.list) {
      ref.read(selectedMapCafeIdProvider.notifier).state = null;
    }
    ref.read(exploreViewModeProvider.notifier).state = nextMode;
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(userLocationProvider);
    final filter = ref.watch(cafeFilterProvider);
    final viewMode = ref.watch(exploreViewModeProvider);
    final cafesAsync = ref.watch(nearbyCafesStateProvider);
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider);
    final advancedCount = filter.activeAdvancedFilterCount;
    final topPadding = MediaQuery.paddingOf(context).top;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [
                            AppColors.darkSurface.withValues(alpha: 0.78),
                            AppColors.darkBackground.withValues(alpha: 0.62),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.72),
                            Colors.white.withValues(alpha: 0.56),
                          ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? AppColors.darkGlassBorder
                          : Colors.white.withValues(alpha: 0.85),
                      width: 1.0,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, topPadding + 12, 16, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'SpotWFC',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      color: textPrimary,
                                      letterSpacing: -0.6,
                                    ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: _LocationChipButton(
                                    label: location.displayLabel,
                                    isGps: location.isGps,
                                    onTap: _openCityPicker,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'Pengaturan',
                                onPressed: () =>
                                    showAppSettingsBottomSheet(context),
                                icon: Icon(
                                  Icons.settings_outlined,
                                  color: textPrimary,
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 11),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: _onSearchChanged,
                                  onSubmitted: _applySearchImmediately,
                                  textInputAction: TextInputAction.search,
                                  decoration: InputDecoration(
                                    hintText: 'Cari nama kafe atau jalan...',
                                    prefixIcon: Icon(
                                      Icons.search_rounded,
                                      color: textMuted,
                                    ),
                                    suffixIcon: _hasSearchText
                                        ? IconButton(
                                            tooltip: 'Hapus pencarian',
                                            onPressed: () {
                                              _searchController.clear();
                                              _applySearchImmediately('');
                                            },
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                            ),
                                          )
                                        : null,
                                    filled: true,
                                    fillColor: isDark
                                        ? AppColors.darkSurfaceElevated
                                              .withValues(alpha: 0.86)
                                        : Colors.white.withValues(alpha: 0.78),
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(
                                        color: isDark
                                            ? AppColors.darkGlassBorder
                                            : Colors.white.withValues(
                                                alpha: 0.9,
                                              ),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(
                                        color: isDark
                                            ? AppColors.darkGlassBorder
                                            : Colors.white.withValues(
                                                alpha: 0.9,
                                              ),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(
                                        color: primary,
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
                    ExploreQuickFilterRow(filter: filter),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: cafesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Padding(
                padding: const EdgeInsets.only(bottom: 78),
                child: EmptyStateView(
                  icon: Icons.wifi_off_rounded,
                  title: 'Gagal memuat daftar spot',
                  description:
                      'Terjadi kendala saat mengambil data kafe di sekitarmu.',
                  actionLabel: 'Coba Lagi',
                  onAction: () => ref.invalidate(nearbyCafesStateProvider),
                ),
              ),
              data: (state) {
                final cafes = state.cafes;
                if (cafes.isEmpty) {
                  final isUnseededCity =
                      !filter.hasAnyFilter &&
                      !location.isGps &&
                      location.city != CityPresets.purwokerto.name;

                  if (isUnseededCity) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 78),
                      child: EmptyStateView(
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
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 78),
                    child: EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'Belum ada spot yang cocok',
                      description:
                          'Coba longgarkan filter WFC atau reset semua kriteria '
                          'pencarian.',
                      actionLabel: 'Reset Filter',
                      onAction: _resetAllFilters,
                    ),
                  );
                }

                if (viewMode == ExploreViewMode.map) {
                  return Column(
                    children: [
                      if (state.isOfflineFallback)
                        OfflineFallbackBanner(
                          onRetry: () =>
                              ref.invalidate(nearbyCafesStateProvider),
                        ),
                      Expanded(
                        child: ExploreMapView(
                          cafes: cafes,
                          userLocation: location,
                          onOpenDetail: _openCafeDetail,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    if (state.isOfflineFallback)
                      OfflineFallbackBanner(
                        onRetry: () => ref.invalidate(nearbyCafesStateProvider),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _handleRefresh,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
                          itemCount: cafes.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final cafe = cafes[index];
                            return CafeCard(
                              key: ValueKey(cafe.id),
                              cafe: cafe,
                              isBookmarked: bookmarkedIds.contains(cafe.id),
                              onTap: () => _openCafeDetail(cafe),
                              onToggleBookmark: () => ref
                                  .read(bookmarkedIdsProvider.notifier)
                                  .toggleCafe(cafe),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: (cafesAsync.valueOrNull?.cafes.isNotEmpty ?? false)
          ? Padding(
              padding: const EdgeInsets.only(bottom: 78),
              child: _LiquidGlassViewModeButton(
                viewMode: viewMode,
                onPressed: () => _toggleViewMode(viewMode),
              ),
            )
          : null,
    );
  }
}

class _LiquidGlassViewModeButton extends StatelessWidget {
  const _LiquidGlassViewModeButton({
    required this.viewMode,
    required this.onPressed,
  });

  final ExploreViewMode viewMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isList = viewMode == ExploreViewMode.list;
    final label = isList ? 'Lihat Peta' : 'Lihat Daftar';
    final icon = isList ? Icons.map_rounded : Icons.view_list_rounded;

    return Semantics(
      button: true,
      label: label,
      child: LiquidGlassContainer(
        isDark: true,
        blurSigma: 20,
        borderRadius: BorderRadius.circular(999),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 19, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primarySoft = isDark
        ? AppColors.darkPrimarySoft
        : AppColors.primarySoft;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primarySoft.withValues(alpha: 0.92),
                (isDark ? AppColors.darkSurfaceElevated : Colors.white)
                    .withValues(alpha: 0.8),
              ],
            ),
            border: Border.all(
              color: isDark
                  ? primary.withValues(alpha: 0.3)
                  : Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? AppColors.darkGlassShadow
                    : const Color(0x120C2822),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isGps ? Icons.my_location_rounded : Icons.location_on_rounded,
                size: 14,
                color: primary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: primary),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primarySoft = isDark
        ? AppColors.darkPrimarySoft
        : AppColors.primarySoft;
    final iconColor = isActive
        ? primary
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    return Semantics(
      button: true,
      label: isActive
          ? 'Filter lanjutan, $activeCount aktif'
          : 'Filter lanjutan',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: isActive
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            primarySoft,
                            (isDark
                                    ? AppColors.darkSurfaceElevated
                                    : Colors.white)
                                .withValues(alpha: 0.85),
                          ],
                        )
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [
                                  AppColors.darkSurfaceElevated.withValues(
                                    alpha: 0.88,
                                  ),
                                  AppColors.darkSurface.withValues(alpha: 0.78),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.85),
                                  Colors.white.withValues(alpha: 0.65),
                                ],
                        ),
                  border: Border.all(
                    color: isActive
                        ? primary.withValues(alpha: 0.65)
                        : (isDark
                              ? AppColors.darkGlassBorder
                              : Colors.white.withValues(alpha: 0.92)),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? AppColors.darkGlassShadow
                          : const Color(0x100C2822),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(Icons.tune_rounded, color: iconColor),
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
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB35D28), AppColors.secondary],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  '$activeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
