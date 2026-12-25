import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_sheet.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_report.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

/// Opens a Liquid Glass modal bottom sheet allowing manual city selection,
/// GPS retry, or submitting a new city expansion request (PRD Sections 4.2 & 8).
Future<CityPreset?> showCityPickerBottomSheet(
  BuildContext context, {
  bool showGpsOption = true,
}) {
  return showModalBottomSheet<CityPreset>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: liquidGlassBarrierColor,
    elevation: 0,
    builder: (_) => _CityPickerBottomSheet(showGpsOption: showGpsOption),
  );
}

/// Opens a dialog to request support for a city not yet covered.
Future<void> showRequestCityDialog(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    builder: (_) => _RequestCityDialog(
      onSubmit: (input) =>
          ref.read(cafeReportRepositoryProvider).submitCityRequest(input),
    ),
  );
}

class _CityPickerBottomSheet extends ConsumerStatefulWidget {
  const _CityPickerBottomSheet({required this.showGpsOption});

  final bool showGpsOption;

  @override
  ConsumerState<_CityPickerBottomSheet> createState() =>
      _CityPickerBottomSheetState();
}

class _CityPickerBottomSheetState
    extends ConsumerState<_CityPickerBottomSheet> {
  bool _isRequestingGps = false;

  Future<void> _useCurrentGps() async {
    setState(() => _isRequestingGps = true);
    final result = await ref
        .read(userLocationProvider.notifier)
        .requestGpsLocation();
    if (!mounted) {
      return;
    }
    setState(() => _isRequestingGps = false);

    if (result.isGranted) {
      await ref.read(locationOnboardingProvider.notifier).completeOnboarding();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      return;
    }

    final message = result.message;
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLocation = ref.watch(userLocationProvider);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primarySoft = isDark
        ? AppColors.darkPrimarySoft
        : AppColors.primarySoft;
    final unselectedFill = isDark
        ? AppColors.darkSurfaceElevated.withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.72);
    final unselectedBorder = isDark
        ? AppColors.darkGlassBorder
        : Colors.white.withValues(alpha: 0.9);
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final goodFg = isDark
        ? AppColors.darkGoodForeground
        : AppColors.goodForeground;
    final goodBg = isDark
        ? AppColors.darkGoodBackground
        : AppColors.goodBackground;

    return LiquidGlassSheet(
      maxHeightFactor: 0.94,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pilih Area Pencarian', style: textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            'Pilih kota secara manual atau aktifkan GPS untuk mencari spot '
            'terdekat.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          if (widget.showGpsOption) ...[
            ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: activeLocation.isGps ? primary : unselectedBorder,
                  width: 1.2,
                ),
              ),
              tileColor: activeLocation.isGps
                  ? primarySoft.withValues(alpha: 0.85)
                  : unselectedFill,
              leading: _isRequestingGps
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.my_location_rounded, color: primary),
              title: const Text(
                'Gunakan GPS Saat Ini',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Deteksi radius kafe secara real-time'),
              onTap: _isRequestingGps ? null : _useCurrentGps,
            ),
            const SizedBox(height: 8),
          ],
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: CityPresets.all.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final preset = CityPresets.all[index];
                final isSelected =
                    !activeLocation.isGps && activeLocation.city == preset.name;
                final isPilot = preset.name == CityPresets.purwokerto.name;

                return ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isSelected ? primary : unselectedBorder,
                      width: 1.2,
                    ),
                  ),
                  tileColor: isSelected
                      ? primarySoft.withValues(alpha: 0.85)
                      : unselectedFill,
                  leading: Icon(
                    Icons.location_city_rounded,
                    color: isSelected ? primary : textSecondary,
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          preset.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (isPilot) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: goodBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Pilot MVP',
                            style: TextStyle(
                              color: goodFg,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(preset.province),
                  trailing: isSelected
                      ? Icon(Icons.check_circle_rounded, color: primary)
                      : null,
                  onTap: () => Navigator.of(context).pop(preset),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => showRequestCityDialog(context, ref),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Request Kota Baru'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCityDialog extends StatefulWidget {
  const _RequestCityDialog({required this.onSubmit});

  final Future<void> Function(CityRequestInput input) onSubmit;

  @override
  State<_RequestCityDialog> createState() => _RequestCityDialogState();
}

class _RequestCityDialogState extends State<_RequestCityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();
  final _provinceController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _cityController.dispose();
    _provinceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmit(
        CityRequestInput(
          cityName: _cityController.text,
          province: _provinceController.text,
          note: _noteController.text,
        ),
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permintaan kota baru berhasil dicatat. Terima kasih!'),
        ),
      );
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengirim permintaan kota. Coba lagi sebentar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Request Kota Baru'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'Nama Kota',
                hintText: 'Contoh: Malang',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.length < 2) {
                  return 'Masukkan minimal 2 karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _provinceController,
              decoration: const InputDecoration(
                labelText: 'Provinsi (Opsional)',
                hintText: 'Contoh: Jawa Timur',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Area / Kampus (Opsional)',
                hintText: 'Contoh: Sekitar UB / Suhat',
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                )
              : const Text('Kirim'),
        ),
      ],
    );
  }
}
