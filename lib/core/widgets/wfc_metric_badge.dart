import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Semantic tone for WFC technical badges.
enum WfcMetricTone { good, moderate, neutral, closed }

/// Reusable frosted glass indicator showing an icon and concise status label
/// with semantic colors (PRD Section 4.3).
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (foreground, background) = switch (tone) {
      WfcMetricTone.good =>
        isDark
            ? (AppColors.darkGoodForeground, AppColors.darkGoodBackground)
            : (AppColors.goodForeground, AppColors.goodBackground),
      WfcMetricTone.moderate =>
        isDark
            ? (
                AppColors.darkModerateForeground,
                AppColors.darkModerateBackground,
              )
            : (AppColors.moderateForeground, AppColors.moderateBackground),
      WfcMetricTone.neutral =>
        isDark
            ? (AppColors.darkNeutralForeground, AppColors.darkNeutralBackground)
            : (AppColors.neutralForeground, AppColors.neutralBackground),
      WfcMetricTone.closed =>
        isDark
            ? (AppColors.darkClosedForeground, AppColors.darkClosedBackground)
            : (AppColors.closedForeground, AppColors.closedBackground),
    };

    if (expanded) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    background.withValues(alpha: 0.92),
                    Color.alphaBlend(
                      Colors.black.withValues(alpha: 0.16),
                      background,
                    ),
                  ]
                : [
                    Color.alphaBlend(
                      background.withValues(alpha: 0.72),
                      Colors.white.withValues(alpha: 0.85),
                    ),
                    background.withValues(alpha: 0.82),
                  ],
          ),
          border: Border.all(
            color: isDark
                ? foreground.withValues(alpha: 0.24)
                : Colors.white.withValues(alpha: 0.88),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: foreground.withValues(alpha: isDark ? 0.12 : 0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.black.withValues(alpha: 0.24)
                    : Colors.white.withValues(alpha: 0.72),
                border: Border.all(color: foreground.withValues(alpha: 0.2)),
              ),
              child: Icon(icon, size: 18, color: foreground),
            ),
            const SizedBox(height: 10),
            if (title != null)
              Text(
                title ?? '',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: foreground.withValues(alpha: 0.88),
                  fontWeight: FontWeight.w500,
                ),
              ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            background.withValues(alpha: 0.94),
            background.withValues(alpha: isDark ? 0.82 : 0.72),
          ],
        ),
        border: Border.all(
          color: isDark
              ? foreground.withValues(alpha: 0.22)
              : Color.alphaBlend(
                  foreground.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.8),
                ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
