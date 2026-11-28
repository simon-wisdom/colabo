import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// One tab in the bottom navigation bar.
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Shows a count badge when greater than zero.
  final int badgeCount;
}

/// The five-tab bottom navigation bar.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: <Widget>[
        for (final item in items)
          NavigationDestination(
            label: item.label,
            icon: _icon(context, item, selected: false),
            selectedIcon: _icon(context, item, selected: true),
          ),
      ],
    );
  }

  Widget _icon(BuildContext context, AppNavItem item, {required bool selected}) {
    final colors = context.colors;
    final icon = Icon(selected ? item.selectedIcon : item.icon);
    if (item.badgeCount <= 0) return icon;
    return Badge(
      label: Text(item.badgeCount > 99 ? '99+' : '${item.badgeCount}'),
      backgroundColor: colors.primary,
      textColor: colors.onPrimary,
      child: icon,
    );
  }
}
