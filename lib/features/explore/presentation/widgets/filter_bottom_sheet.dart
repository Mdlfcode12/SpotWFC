import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_sheet.dart';
import 'package:spot_wfc/core/widgets/selectable_chip.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

/// Opens the Advanced Filter Bottom Sheet with iOS Liquid Glass styling and
/// returns the applied [CafeFilter], or `null` if dismissed (PRD Section 4.2).
Future<CafeFilter?> showFilterBottomSheet(
  BuildContext context, {
  required CafeFilter initialFilter,
}) {
  return showModalBottomSheet<CafeFilter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: liquidGlassBarrierColor,
    elevation: 0,
    builder: (_) => _FilterBottomSheet(initialFilter: initialFilter),
  );
}

class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet({required this.initialFilter});

  final CafeFilter initialFilter;

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late CafeFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  void _toggleFacility(FacilityType facility) {
    final updated = Set<FacilityType>.of(_draft.requiredFacilities);
    if (!updated.remove(facility)) {
      updated.add(facility);
    }
    setState(() {
      _draft = _draft.copyWith(requiredFacilities: updated);
    });
  }

  void _resetAdvanced() {
    setState(() {
      _draft = _draft.copyWith(
        outletStatus: null,
        wifiSpeed: null,
        noiseLevel: null,
        requiredFacilities: const {},
        sortBy: CafeSortBy.nearest,
        radiusMeters: CafeFilter.defaultRadiusMeters,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark
        ? AppColors.darkGlassBorderSubtle
        : AppColors.glassBorderSubtle;

    return LiquidGlassSheet(
      maxHeightFactor: 0.84,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Filter Lanjutan WFC',
                    style: textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup filter',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Urutkan Berdasarkan', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in CafeSortBy.values)
                        SelectableChip(
                          label: option.label,
                          icon: switch (option) {
                            CafeSortBy.nearest => Icons.near_me_rounded,
                            CafeSortBy.cheapest => Icons.payments_outlined,
                            CafeSortBy.bestWfc =>
                              Icons.workspace_premium_rounded,
                          },
                          selected: _draft.sortBy == option,
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(sortBy: option),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Radius Pencarian', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final preset in CafeFilter.radiusPresets)
                        SelectableChip(
                          label: preset.label,
                          selected: _draft.radiusMeters == preset.meters,
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              radiusMeters: preset.meters,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Colokan Listrik', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SelectableChip(
                        label: 'Semua',
                        selected: _draft.outletStatus == null,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(outletStatus: null),
                        ),
                      ),
                      SelectableChip(
                        label: 'Tiap Meja',
                        icon: Icons.power_rounded,
                        selected: _draft.outletStatus == OutletStatus.banyak,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            outletStatus: OutletStatus.banyak,
                          ),
                        ),
                      ),
                      SelectableChip(
                        label: 'Terbatas',
                        selected: _draft.outletStatus == OutletStatus.terbatas,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            outletStatus: OutletStatus.terbatas,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Kecepatan Wi-Fi', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SelectableChip(
                        label: 'Semua',
                        selected: _draft.wifiSpeed == null,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(wifiSpeed: null),
                        ),
                      ),
                      SelectableChip(
                        label: 'Kencang',
                        icon: Icons.wifi_rounded,
                        selected: _draft.wifiSpeed == WifiSpeed.kencang,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            wifiSpeed: WifiSpeed.kencang,
                          ),
                        ),
                      ),
                      SelectableChip(
                        label: 'Standar',
                        selected: _draft.wifiSpeed == WifiSpeed.standar,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            wifiSpeed: WifiSpeed.standar,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Suasana & Akustik', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SelectableChip(
                        label: 'Semua',
                        selected: _draft.noiseLevel == null,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(noiseLevel: null),
                        ),
                      ),
                      SelectableChip(
                        label: 'Tenang',
                        icon: Icons.graphic_eq_rounded,
                        selected: _draft.noiseLevel == NoiseLevel.tenang,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            noiseLevel: NoiseLevel.tenang,
                          ),
                        ),
                      ),
                      SelectableChip(
                        label: 'Sedang',
                        selected: _draft.noiseLevel == NoiseLevel.sedang,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            noiseLevel: NoiseLevel.sedang,
                          ),
                        ),
                      ),
                      SelectableChip(
                        label: 'Ramai',
                        selected: _draft.noiseLevel == NoiseLevel.ramai,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            noiseLevel: NoiseLevel.ramai,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Fasilitas Tambahan', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final facility in FacilityType.values)
                        SelectableChip(
                          label: facility.label,
                          selected: _draft.requiredFacilities.contains(
                            facility,
                          ),
                          onTap: () => _toggleFacility(facility),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: dividerColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _resetAdvanced,
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_draft),
                    child: Text(
                      _draft.activeAdvancedFilterCount > 0
                          ? 'Terapkan Filter (${_draft.activeAdvancedFilterCount})'
                          : 'Terapkan Filter',
                    ),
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
