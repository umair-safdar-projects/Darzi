import 'package:flutter/material.dart';
import 'package:darzis/core/theme/app_colors.dart';

/// Custom floating bottom navigation — cobalt pill bar with silver/white icons.
class FloatingBentoNav extends StatelessWidget {
  const FloatingBentoNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.centerAction,
    required this.centerIcon,
    required this.centerTooltip,
    required this.items,
  });

  /// Screen index 0–3 (dashboard, register, calendar, customers).
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback centerAction;
  final IconData centerIcon;
  final String centerTooltip;
  final List<FloatingBentoNavItem> items;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 16),
      child: SizedBox(
        height: 72,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.navBarBackground,
                borderRadius: BorderRadius.circular(AppColors.bentoRadius),
                boxShadow: AppColors.navBarShadow,
              ),
              child: Row(
                children: [
                  _NavItem(
                    item: items[0],
                    isSelected: currentIndex == 0,
                    onTap: () => onTabSelected(0),
                  ),
                  _NavItem(
                    item: items[1],
                    isSelected: currentIndex == 1,
                    onTap: () => onTabSelected(1),
                  ),
                  const Expanded(child: SizedBox()),
                  _NavItem(
                    item: items[2],
                    isSelected: currentIndex == 2,
                    onTap: () => onTabSelected(2),
                  ),
                  _NavItem(
                    item: items[3],
                    isSelected: currentIndex == 3,
                    onTap: () => onTabSelected(3),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -8,
              child: Tooltip(
                message: centerTooltip,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: centerAction,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: AppColors.cobaltCoralGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentCoral.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(centerIcon, color: Colors.white, size: 26),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FloatingBentoNavItem {
  const FloatingBentoNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final FloatingBentoNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.navIconActive : AppColors.navIconInactive;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppColors.bentoRadius),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isSelected ? item.activeIcon : item.icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
              if (isSelected)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.accentCoral,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
