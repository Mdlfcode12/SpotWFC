import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_background.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/features/bookmarks/presentation/screens/bookmarks_screen.dart';
import 'package:spot_wfc/features/contribute/presentation/screens/contribute_screen.dart';
import 'package:spot_wfc/features/explore/presentation/screens/explore_screen.dart';

/// Root 3-tab bottom navigation shell with a floating iOS Liquid Glass
/// capsule bar (PRD Section 4.1).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const ExploreScreen(),
      BookmarksScreen(onExploreTap: () => setState(() => _currentIndex = 0)),
      const ContributeScreen(),
    ];
  }

  static const List<_NavTabItem> _tabs = [
    _NavTabItem(
      label: 'Eksplorasi',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
    ),
    _NavTabItem(
      label: 'Tersimpan',
      icon: Icons.bookmark_border_rounded,
      selectedIcon: Icons.bookmark_rounded,
    ),
    _NavTabItem(
      label: 'Kontribusi',
      icon: Icons.add_circle_outline_rounded,
      selectedIcon: Icons.add_circle_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LiquidGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: _LiquidGlassBottomBar(
          tabs: _tabs,
          currentIndex: _currentIndex,
          onSelect: (index) => setState(() => _currentIndex = index),
        ),
      ),
    );
  }
}

class _NavTabItem {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _LiquidGlassBottomBar extends StatelessWidget {
  const _LiquidGlassBottomBar({
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<_NavTabItem> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: LiquidGlassContainer(
          blurSigma: 24,
          borderRadius: BorderRadius.circular(32),
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _LiquidGlassTabButton(
                    item: tabs[i],
                    isSelected: i == currentIndex,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassTabButton extends StatelessWidget {
  const _LiquidGlassTabButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _NavTabItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final color = isSelected
        ? primary
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: isSelected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              AppColors.darkPrimary.withValues(alpha: 0.22),
                              AppColors.darkPrimarySoft.withValues(alpha: 0.55),
                            ]
                          : [
                              AppColors.primary.withValues(alpha: 0.16),
                              AppColors.primaryLight.withValues(alpha: 0.10),
                            ],
                    )
                  : null,
              border: isSelected
                  ? Border.all(
                      color: isDark
                          ? AppColors.darkPrimary.withValues(alpha: 0.28)
                          : Colors.white.withValues(alpha: 0.72),
                      width: 1.0,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSelected ? item.selectedIcon : item.icon,
                  size: 22,
                  color: color,
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
