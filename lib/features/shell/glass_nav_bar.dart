import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/widgets/header.dart';

/// One destination in [FloatingBottomBar]. [pageIndex] maps the item back to
/// the PageView index in the shell so items and pages can differ (e.g. a
/// "More" centre action or hidden overflow tabs).
class FloatingNavItem {
  const FloatingNavItem({
    required this.icon,
    required this.label,
    required this.pageIndex,
    this.activeIcon,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final int pageIndex;
}

/// Wallet-style bottom bar: full-width white surface, 28px top radius, soft
/// upward shadow, 11px labels (active dark / inactive muted) and a raised
/// 84px gradient centre action button.
class FloatingBottomBar extends StatelessWidget {
  const FloatingBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.items,
    this.centerIcon = Icons.qr_code_scanner_rounded,
    this.onCenterTap,
    this.centerLabel = 'Scan',
  });

  /// Currently selected *page* index (matched against item.pageIndex).
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<FloatingNavItem> items;
  final IconData centerIcon;
  final VoidCallback? onCenterTap;
  final String centerLabel;

  static const double barHeight = 92;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x140A1AA6), // soft upward blue-tinted shadow
                  blurRadius: 30,
                  offset: Offset(0, -8),
                ),
                BoxShadow(
                  color: Color(0x0D101828),
                  blurRadius: 14,
                  offset: Offset(0, -2),
                ),
              ],
      ),
      child: SizedBox(
        height: barHeight + bottomInset,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Items row
              Positioned.fill(
                child: Row(
                  children: [
                    for (final item in items.take(2))
                      Expanded(
                        child: _NavItem(
                          item: item,
                          selected: item.pageIndex == selectedIndex,
                          onTap: () => onSelect(item.pageIndex),
                        ),
                      ),
                    // Spacer for the raised centre button.
                    const SizedBox(width: 76),
                    for (final item in items.skip(2))
                      Expanded(
                        child: _NavItem(
                          item: item,
                          selected: item.pageIndex == selectedIndex,
                          onTap: () => onSelect(item.pageIndex),
                        ),
                      ),
                  ],
                ),
              ),
              // Raised centre action button.
              if (onCenterTap != null)
                Positioned(
                  top: -30,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Pressable(
                      onTap: onCenterTap,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: isDark
                              ? AppColors.brandGradientDark
                              : AppColors.brandGradient,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x59001CED), // rgba(0,28,237,.35)
                              blurRadius: 24,
                              offset: Offset(0, 12),
                            ),
                          ],
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Icon(centerIcon, color: Colors.white, size: 30),
                      ),
                    ),
                  ),
                )
              else
                // Decorative centre notch when no action is wired.
                Positioned(
                  top: -14,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 56,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = context.isDarkMode
        ? AppColors.brandLight
        : AppColors.brand;
    final inactiveColor = context.isDarkMode
        ? AppColors.darkTextSecondary
        : AppColors.textMuted;
    final color = selected ? activeColor : inactiveColor;

    return Pressable(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: color),
            duration: AppMotion.normal,
            curve: AppMotion.easeOut,
            builder: (context, c, child) => IconTheme(
              data: IconThemeData(color: c, size: 24),
              child: child!,
            ),
            child: Icon(selected
                ? (item.activeIcon ?? item.icon)
                : item.icon),
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: AppMotion.fast,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: color,
            ),
            child: Text(item.label, maxLines: 1),
          ),
        ],
      ),
    );
  }
}

/// Extra bottom padding scroll views need so their last items clear the
/// floating bottom bar.
const double kGlassNavBarClearance = FloatingBottomBar.barHeight + 40;
