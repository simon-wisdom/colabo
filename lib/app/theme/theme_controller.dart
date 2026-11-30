import 'package:flutter/material.dart';

/// Holds the chosen theme. Dark is the default. Settings changes it later.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.dark);
}
