import 'package:collabo/core/components/layout/bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The five-tab shell: Home, Spaces, Groups, Wallet, Profile.
class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const List<AppNavItem> items = <AppNavItem>[
    AppNavItem(label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
    AppNavItem(label: 'Spaces', icon: Icons.explore_outlined, selectedIcon: Icons.explore_rounded),
    AppNavItem(label: 'Groups', icon: Icons.groups_outlined, selectedIcon: Icons.groups_rounded),
    AppNavItem(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
    ),
    AppNavItem(label: 'Profile', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppBottomNavBar(
        items: items,
        currentIndex: shell.currentIndex,
        onTap: (index) => shell.goBranch(index, initialLocation: index == shell.currentIndex),
      ),
    );
  }
}
