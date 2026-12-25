import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/cafe_card.dart';
import 'package:spot_wfc/core/widgets/empty_state_view.dart';
import 'package:spot_wfc/core/widgets/selectable_chip.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';

/// Phase 1 Explore screen showing quick-filter chips and local Purwokerto
/// cafe cards. Map View, Location Prompt, Filter Bottom Sheet, and Detail
/// Screen will be expanded in Phase 2.
class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(activeCityProvider);
    final filter = ref.watch(cafeFilterProvider);
    final cafesAsync = ref.watch(nearbyCafesProvider);
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SpotWFC'),
            Text(
              'Area ${city.name} • Data Lokal MVP',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (filter.hasAnyFilter)
            TextButton(
              onPressed: () => ref.read(cafeFilterProvider.notifier).reset(),
              child: const Text('Reset'),
            ),
        ],
      ),
      body: Column(
        children: [
          _QuickFilterRow(filter: filter),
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
                  return EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'Belum ada spot yang cocok',
                    description:
                        'Coba longgarkan filter WFC atau reset semua kriteria '
                        'pencarian.',
                    actionLabel: 'Reset Filter',
                    onAction: () =>
                        ref.read(cafeFilterProvider.notifier).reset(),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  itemCount: cafes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final cafe = cafes[index];
                    return CafeCard(
                      cafe: cafe,
                      isBookmarked: bookmarkedIds.contains(cafe.id),
                      onToggleBookmark: () => ref
                          .read(bookmarkedIdsProvider.notifier)
                          .toggle(cafe.id),
                    );
                  },
                );
              },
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
      height: 58,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
