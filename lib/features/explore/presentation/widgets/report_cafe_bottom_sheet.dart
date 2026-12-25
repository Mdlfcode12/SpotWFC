import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_sheet.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_report.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';

/// Opens a Liquid Glass modal bottom sheet to report outdated or inaccurate
/// cafe data (PRD Section 4.2).
Future<bool?> showReportCafeBottomSheet(
  BuildContext context, {
  required String cafeId,
  required String cafeName,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: liquidGlassBarrierColor,
    elevation: 0,
    builder: (_) => _ReportCafeBottomSheet(cafeId: cafeId, cafeName: cafeName),
  );
}

class _ReportCafeBottomSheet extends ConsumerStatefulWidget {
  const _ReportCafeBottomSheet({required this.cafeId, required this.cafeName});

  final String cafeId;
  final String cafeName;

  @override
  ConsumerState<_ReportCafeBottomSheet> createState() =>
      _ReportCafeBottomSheetState();
}

class _ReportCafeBottomSheetState
    extends ConsumerState<_ReportCafeBottomSheet> {
  final _noteController = TextEditingController();
  CafeReportType _selectedType = CafeReportType.infoSalah;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(cafeReportRepositoryProvider)
          .submitReport(
            CafeReportInput(
              cafeId: widget.cafeId,
              reportType: _selectedType,
              note: _noteController.text,
            ),
          );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengirim laporan. Coba lagi sebentar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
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
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return LiquidGlassSheet(
      maxHeightFactor: 0.94,
      padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Laporkan Perubahan Info', style: textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(
              widget.cafeName,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            for (final type in CafeReportType.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: _selectedType == type ? primary : unselectedBorder,
                      width: 1.2,
                    ),
                  ),
                  tileColor: _selectedType == type
                      ? primarySoft.withValues(alpha: 0.85)
                      : unselectedFill,
                  leading: Icon(
                    _selectedType == type
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: _selectedType == type ? primary : textMuted,
                  ),
                  title: Text(
                    type.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => setState(() => _selectedType = type),
                ),
              ),
            const SizedBox(height: 6),
            TextField(
              controller: _noteController,
              maxLines: 2,
              maxLength: 300,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                labelText: 'Catatan Tambahan (Opsional)',
                hintText:
                    'Contoh: Jam tutup pindah jadi 21.00 atau Wi-Fi sedang gangguan.',
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : const Text('Kirim Laporan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
