import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';

/// Interactive iOS Liquid Glass pill chip with animated active/inactive
/// gradient, optical specular border, and soft glow transition.
class SelectableChip extends StatelessWidget {
  const SelectableChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foregroundColor = selected
        ? (isDark ? AppColors.darkBackground : Colors.white)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [Color(0xFF62C8A3), AppColors.darkPrimary]
                          : const [
                              AppColors.primaryLight,
                              AppColors.primaryDark,
                            ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              AppColors.darkSurfaceElevated.withValues(
                                alpha: 0.88,
                              ),
                              AppColors.darkSurface.withValues(alpha: 0.78),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.82),
                              Colors.white.withValues(alpha: 0.60),
                            ],
                    ),
              border: Border.all(
                color: selected
                    ? Colors.white.withValues(alpha: isDark ? 0.28 : 0.35)
                    : (isDark
                          ? AppColors.darkGlassBorder
                          : Colors.white.withValues(alpha: 0.90)),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: selected
                      ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                            .withValues(alpha: 0.26)
                      : (isDark
                            ? AppColors.darkGlassShadow
                            : const Color(0x100C2822)),
                  blurRadius: selected ? 12 : 8,
                  offset: Offset(0, selected ? 4 : 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: foregroundColor),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
