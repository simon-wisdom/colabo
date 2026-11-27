import 'package:collabo/app/theme/app_colors.dart';
import 'package:collabo/app/theme/app_dark_theme.dart';
import 'package:collabo/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dark theme uses the Colabo palette', () {
    final theme = AppDarkTheme.theme;
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.midnight);
    expect(theme.colorScheme.primary, AppColors.electricPurple);
    expect(theme.colorScheme.secondary, AppColors.neonCyan);
    expect(theme.colorScheme.tertiary, AppColors.lime);
    expect(theme.colorScheme.surface, AppColors.surface);
    expect(theme.colorScheme.onSurface, AppColors.cloudWhite);
  });

  test('light theme uses Cloud White as the background', () {
    final theme = AppTheme.light;
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppColors.cloudWhite);
    expect(theme.colorScheme.primary, AppColors.electricPurple);
  });

  test('text is never smaller than 12', () {
    final styles = AppDarkTheme.theme.textTheme;
    for (final style in <TextStyle?>[
      styles.bodySmall,
      styles.labelSmall,
      styles.labelMedium,
    ]) {
      expect(style!.fontSize, greaterThanOrEqualTo(12));
    }
  });
}
