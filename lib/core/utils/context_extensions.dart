import 'package:flutter/material.dart';

/// Short access to theme values so widgets never hardcode colours or styles.
extension AppContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Screen background (Midnight in dark mode, Cloud White in light mode).
  Color get background => Theme.of(this).scaffoldBackgroundColor;

  /// Lime: success and positive indicators.
  Color get success => Theme.of(this).colorScheme.tertiary;

  /// Neon Cyan: highlights.
  Color get highlight => Theme.of(this).colorScheme.secondary;

  /// Softer text colour for secondary information.
  Color get muted => Theme.of(this).colorScheme.onSurfaceVariant;
}
