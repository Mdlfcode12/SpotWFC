import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Semantic tone for WFC technical badges.
enum WfcMetricTone { good, moderate, neutral, closed }

/// Reusable visual indicator showing an icon and concise status label with
/// semantic colors (PRD Section 4.3).
class WfcMetricBadge extends StatelessWidget {
  const WfcMetricBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.tone,
    this.expanded = false,
    this.title,
  });

  final IconData icon;
  final String label;
  final WfcMetricTone tone;
  final bool expanded;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (tone) {
      WfcMetricTone.good => (
        AppColors.goodForeground,
        AppColors.goodBackground,
      ),
      WfcMetricTone.moderate => (
        AppColors.moderateForeground,
        AppColors.moderateBackground,
      ),
      WfcMetricTone.neutral => (
        AppColors.neutralForeground,
        AppColors.neutralBackground,
      ),
      WfcMetricTone.closed => (
        AppColors.closedForeground,
        AppColors.closedBackground,
      ),
    };

    if (expanded) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: foreground),
            const SizedBox(height: 8),
            if (title != null)
              Text(
                title ?? '',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: foreground.withValues(alpha: 0.85),
                ),
              ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
