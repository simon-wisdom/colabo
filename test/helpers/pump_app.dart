import 'package:collabo/app/theme/app_dark_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] inside a themed app so components get the Colabo theme.
Future<void> pumpApp(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppDarkTheme.theme,
      home: Scaffold(body: child),
    ),
  );
}
