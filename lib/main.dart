import 'package:collabo/app/gallery/component_gallery_screen.dart';
import 'package:collabo/app/theme/app_dark_theme.dart';
import 'package:collabo/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Temporary entry point for Section B: it shows the component gallery.
/// Section C replaces this with the real app (router, shell and auth).
void main() {
  runApp(const _GalleryApp());
}

class _GalleryApp extends StatefulWidget {
  const _GalleryApp();

  @override
  State<_GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<_GalleryApp> {
  final ValueNotifier<ThemeMode> _themeMode = ValueNotifier<ThemeMode>(ThemeMode.dark);

  @override
  void dispose() {
    _themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Colabo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppDarkTheme.theme,
          themeMode: mode,
          home: ComponentGalleryScreen(themeMode: _themeMode),
        );
      },
    );
  }
}
