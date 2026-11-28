import 'package:collabo/app/theme/app_dark_theme.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/components/layout/bottom_nav_bar.dart';
import 'package:collabo/core/components/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('AppScaffold shows the title and body', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppDarkTheme.theme,
        home: const AppScaffold(title: 'Groups', body: Text('Body')),
      ),
    );

    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('SectionHeader shows the action and handles taps', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      SectionHeader(
        title: 'Upcoming events',
        actionLabel: 'See all',
        onAction: () => taps++,
      ),
    );

    expect(find.text('Upcoming events'), findsOneWidget);
    await tester.tap(find.text('See all'));
    expect(taps, 1);
  });

  testWidgets('AppBottomNavBar switches tabs and shows a badge', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppDarkTheme.theme,
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 0,
            onTap: (i) => index = i,
            items: const <AppNavItem>[
              AppNavItem(
                label: 'Home',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
              ),
              AppNavItem(
                label: 'Spaces',
                icon: Icons.explore_outlined,
                selectedIcon: Icons.explore,
              ),
              AppNavItem(
                label: 'Groups',
                icon: Icons.groups_outlined,
                selectedIcon: Icons.groups,
                badgeCount: 3,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Groups'));
    expect(index, 2);
  });
}
