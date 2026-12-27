import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';

/// Displays local contribution submission history along with a retry action
/// when offline-queued entries are waiting to be synced to Supabase.
class PendingHistoryBanner extends StatelessWidget {
  const PendingHistoryBanner({
    super.key,
    required this.submissions,
    this.isSyncing = false,
    this.onRetrySync,
  });

  final List<ContributionRecord> submissions;
  final bool isSyncing;
  final VoidCallback? onRetrySync;

  @override
  Widget build(BuildContext context) {
    final latest = submissions.first;
    final hasOfflineQueue = submissions.any(
      (record) => record.status == ContributionStatus.queuedOffline,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final modFg = isDark
        ? AppColors.darkModerateForeground
        : AppColors.moderateForeground;

    return LiquidGlassContainer(
      enableBlur: false,
      borderRadius: BorderRadius.circular(18),
      tintColor: modFg,
      borderColor: isDark
          ? AppColors.darkGlassBorder
          : Colors.white.withValues(alpha: 0.88),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.hourglass_top_rounded, color: modFg, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${submissions.length} Usulan Menunggu Moderasi (Pending)',
                      style: TextStyle(
                        color: modFg,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Terakhir: ${latest.name} (${latest.city}) • '
                      '${latest.status.label}',
                      style: TextStyle(color: modFg, fontSize: 12),
                    ),
                    if (submissions.any(
                      (r) =>
                          r.status == ContributionStatus.queuedOffline &&
                          r.photoCount > 0,
                    )) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Catatan: foto antrean offline tidak ikut tersimpan.',
                        style: TextStyle(
                          color: modFg,
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (hasOfflineQueue && onRetrySync != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: isSyncing ? null : onRetrySync,
                style: OutlinedButton.styleFrom(
                  foregroundColor: modFg,
                  side: BorderSide(color: modFg.withValues(alpha: 0.45)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 36),
                ),
                icon: isSyncing
                    ? SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: modFg,
                        ),
                      )
                    : const Icon(Icons.sync_rounded, size: 16),
                label: Text(isSyncing ? 'Mengirim...' : 'Kirim Ulang'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
