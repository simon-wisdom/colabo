import 'package:collabo/app/gallery/component_gallery_screen.dart';
import 'package:collabo/app/theme/app_dark_theme.dart';
import 'package:collabo/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpGallery(WidgetTester tester, ThemeData theme) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: ComponentGalleryScreen(
          themeMode: ValueNotifier<ThemeMode>(ThemeMode.dark),
        ),
      ),
    );
  }

  testWidgets('component gallery builds in dark mode', (tester) async {
    await pumpGallery(tester, AppDarkTheme.theme);

    expect(find.text('Component gallery'), findsOneWidget);
    expect(find.text('Colours'), findsOneWidget);
    expect(find.text('Money'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('component gallery builds in light mode', (tester) async {
    await pumpGallery(tester, AppTheme.light);

    expect(find.text('Component gallery'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the screen states selector switches states', (tester) async {
    await pumpGallery(tester, AppDarkTheme.theme);

    await tester.ensureVisible(find.text('Empty'));
    await tester.tap(find.text('Empty'));
    await tester.pump();
    expect(find.text('No groups yet'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
