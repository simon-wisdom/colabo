import 'package:collabo/app/di.dart';
import 'package:collabo/app/router/app_router.dart';
import 'package:collabo/app/theme/app_dark_theme.dart';
import 'package:collabo/app/theme/app_theme.dart';
import 'package:collabo/app/theme/theme_controller.dart';
import 'package:collabo/data/repositories/interfaces/auth_repository.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/data/repositories/interfaces/user_repository.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:collabo/data/services/notification_service.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// The Colabo app: themes, router and the providers every screen can read.
class ColabApp extends StatefulWidget {
  const ColabApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  State<ColabApp> createState() => _ColabAppState();
}

class _ColabAppState extends State<ColabApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final deps = widget.dependencies;
    _router = createAppRouter(auth: deps.auth, themeController: deps.themeController);
    deps.auth.start();
  }

  @override
  void dispose() {
    _router.dispose();
    widget.dependencies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(value: deps.auth),
        ChangeNotifierProvider<ThemeController>.value(value: deps.themeController),
        Provider<AuthRepository>.value(value: deps.authRepository),
        Provider<UserRepository>.value(value: deps.userRepository),
        Provider<MediaRepository>.value(value: deps.mediaRepository),
        Provider<PollRepository>.value(value: deps.pollRepository),
        Provider<ImagePickerService>.value(value: deps.imagePicker),
        Provider<NotificationService>.value(value: deps.notificationService),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return MaterialApp.router(
            title: 'Colabo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppDarkTheme.theme,
            themeMode: theme.value,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
