import 'package:collabo/app/theme/app_colors.dart';
import 'package:collabo/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Dark theme. This is the default look of Colabo.
abstract final class AppDarkTheme {
  static final ColorScheme _scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.electricPurple,
    onPrimary: AppColors.cloudWhite,
    secondary: AppColors.neonCyan,
    onSecondary: AppColors.midnight,
    tertiary: AppColors.lime,
    onTertiary: AppColors.midnight,
    error: AppColors.error,
    onError: AppColors.cloudWhite,
    surface: AppColors.surface,
    onSurface: AppColors.cloudWhite,
    onSurfaceVariant: AppColors.cloudWhite.withValues(alpha: 0.7),
    outline: AppColors.cloudWhite.withValues(alpha: 0.18),
    outlineVariant: AppColors.cloudWhite.withValues(alpha: 0.1),
    surfaceContainerLowest: AppColors.midnight,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainerHighest: AppColors.surface,
  );

  static ThemeData get theme {
    return AppTheme.build(
      _scheme,
      background: AppColors.midnight,
      accent: AppColors.neonCyan,
    );
  }
}
