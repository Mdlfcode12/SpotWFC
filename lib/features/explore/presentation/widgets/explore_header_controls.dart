import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/core/widgets/selectable_chip.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';

/// Compact non-blur banner displayed when Supabase fetch falls back to local
/// seed data.
class OfflineFallbackBanner extends StatelessWidget {
  const OfflineFallbackBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final modFg = isDark
        ? AppColors.darkModerateForeground
        : AppColors.moderateForeground;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: LiquidGlassContainer(
        enableBlur: false,
        tintColor: modFg,
        borderRadius: BorderRadius.circular(14),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, size: 16, color: modFg),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Menampilkan data offline lokal.',
                style: TextStyle(
                  color: modFg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: modFg,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: const Size(48, 44),
              ),
              child: const Text('Coba Lagi', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal scrollable row of quick WFC filter chips under the Explore
/// search bar.
class ExploreQuickFilterRow extends ConsumerWidget {
  const ExploreQuickFilterRow({super.key, required this.filter});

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
