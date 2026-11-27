import 'package:flutter/material.dart';

/// Inter text styles. The font is a variable font, so the weight is also
/// passed as a font variation. Nothing is smaller than 12.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';

  static TextStyle _style(
    double size,
    FontWeight weight, {
    double height = 1.4,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      fontVariations: <FontVariation>[
        FontVariation.weight(weight.value.toDouble()),
      ],
    );
  }

  /// Colours are applied by the theme, so none are set here.
  static TextTheme get textTheme {
    return TextTheme(
      displayLarge: _style(36, FontWeight.w700, height: 1.2),
      displayMedium: _style(32, FontWeight.w700, height: 1.2),
      displaySmall: _style(28, FontWeight.w700, height: 1.25),
      headlineLarge: _style(26, FontWeight.w700, height: 1.25),
      headlineMedium: _style(24, FontWeight.w700, height: 1.3),
      headlineSmall: _style(20, FontWeight.w600, height: 1.3),
      titleLarge: _style(20, FontWeight.w600, height: 1.3),
      titleMedium: _style(16, FontWeight.w600),
      titleSmall: _style(14, FontWeight.w600),
      bodyLarge: _style(16, FontWeight.w400, height: 1.5),
      bodyMedium: _style(14, FontWeight.w400, height: 1.45),
      bodySmall: _style(12, FontWeight.w400),
      labelLarge: _style(14, FontWeight.w600),
      labelMedium: _style(12, FontWeight.w600),
      labelSmall: _style(12, FontWeight.w500),
    );
  }
}
