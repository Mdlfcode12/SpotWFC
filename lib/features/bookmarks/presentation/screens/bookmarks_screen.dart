import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/widgets/cafe_card.dart';
import 'package:spot_wfc/core/widgets/empty_state_view.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/screens/cafe_detail_screen.dart';

/// Offline-first Saved Spots screen with iOS Liquid Glass frosted AppBar
/// (PRD Section 4.2, Tab 2).
class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key, this.onExploreTap});

  final VoidCallback? onExploreTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider);
    final cafesAsync = ref.watch(bookmarkedCafesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: const LiquidGlassAppBarBackground(alpha: 0.65),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tersimpan'),
            Text(
              '${bookmarkedIds.length} spot WFC disimpan lokal',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: bookmarkedIds.isEmpty
          ? EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'Belum ada spot tersimpan',
              description:
                  'Ketuk ikon bookmark pada kartu kafe untuk menyimpan daftar '
                  'WFC favoritmu langsung di perangkat tanpa perlu login.',
              actionLabel: onExploreTap != null ? 'Mulai Eksplorasi' : null,
              onAction: onExploreTap,
            )
          : cafesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => EmptyStateView(
                icon: Icons.error_outline_rounded,
                title: 'Gagal memuat bookmark',
                description:
                    'Coba muat ulang daftar kafe tersimpan beberapa saat lagi.',
                actionLabel: 'Coba Lagi',
                onAction: () => ref.invalidate(bookmarkedCafesProvider),
              ),
              data: (cafes) {
                if (cafes.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Data spot belum tersedia',
                    description:
                        'Spot yang kamu tandai tidak ditemukan di cache saat ini.',
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    124 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: cafes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final cafe = cafes[index];
                    return CafeCard(
                      cafe: cafe,
                      isBookmarked: bookmarkedIds.contains(cafe.id),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CafeDetailScreen(cafe: cafe),
                        ),
                      ),
                      onToggleBookmark: () => ref
                          .read(bookmarkedIdsProvider.notifier)
                          .toggleCafe(cafe),
                    );
                  },
                );
              },
            ),
    );
  }
}
