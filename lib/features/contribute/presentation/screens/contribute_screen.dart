import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Phase 1 placeholder screen for community spot submissions (PRD Tab 3).
/// Full guided form, coordinate picker, and compressed photo upload arrive in
/// Phase 3.
class ContributeScreen extends StatelessWidget {
  const ContributeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Kontribusi Spot')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.add_location_alt_rounded,
                    color: AppColors.secondary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Bantu Komunitas Temukan Spot WFC Terbaik',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Formulir terpandu untuk mengusulkan kafe baru, menempel URL '
                  'Google Maps, memilih parameter WFC, dan mengunggah maksimal '
                  '3 foto terkompresi akan aktif di Fase 3.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                const _ContributeStepTile(
                  number: '1',
                  title: 'Isi Nama, Alamat & Koordinat',
                  subtitle:
                      'Tempel tautan Google Maps atau pilih titik di peta.',
                ),
                const SizedBox(height: 12),
                const _ContributeStepTile(
                  number: '2',
                  title: 'Pilih Parameter Teknis WFC',
                  subtitle:
                      'Status colokan, kecepatan Wi-Fi, dan suasana ruang.',
                ),
                const SizedBox(height: 12),
                const _ContributeStepTile(
                  number: '3',
                  title: 'Moderasi Sebelum Tayang',
                  subtitle:
                      'Setiap usulan masuk antrean pending agar data tetap akurat.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContributeStepTile extends StatelessWidget {
  const _ContributeStepTile({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
