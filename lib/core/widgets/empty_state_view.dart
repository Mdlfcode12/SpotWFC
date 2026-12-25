import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';

/// Reusable frosted Liquid Glass fallback visual state for empty search
/// results, empty bookmarks, or recoverable errors (PRD Section 4.3).
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primarySoft = isDark
        ? AppColors.darkPrimarySoft
        : AppColors.primarySoft;
    final buttonLabel = actionLabel;
    final buttonCallback = onAction;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: LiquidGlassContainer(
          enableBlur: false,
          borderRadius: BorderRadius.circular(28),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [primarySoft, primarySoft.withValues(alpha: 0.35)],
                  ),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkGlassBorder
                        : Colors.white.withValues(alpha: 0.9),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: 0.16),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(icon, size: 30, color: primary),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                description,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              if (buttonLabel != null && buttonCallback != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: buttonCallback,
                  child: Text(buttonLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
