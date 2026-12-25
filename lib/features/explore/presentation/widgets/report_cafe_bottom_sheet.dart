import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_report.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';

/// Opens a modal bottom sheet to report outdated or inaccurate cafe data
/// (PRD Section 4.2).
Future<bool?> showReportCafeBottomSheet(
  BuildContext context, {
  required String cafeId,
  required String cafeName,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Laporkan Perubahan Info', style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                widget.cafeName,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              for (final type in CafeReportType.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _selectedType == type
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    tileColor: _selectedType == type
                        ? AppColors.primarySoft
                        : AppColors.surface,
                    leading: Icon(
                      _selectedType == type
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: _selectedType == type
                          ? AppColors.primary
                          : AppColors.textMuted,
                    ),
                    title: Text(
                      type.label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () => setState(() => _selectedType = type),
                  ),
                ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                maxLength: 300,
                decoration: InputDecoration(
                  labelText: 'Catatan Tambahan (Opsional)',
                  hintText:
                      'Contoh: Jam tutup pindah jadi 21.00 atau Wi-Fi sedang gangguan.',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kirim Laporan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
