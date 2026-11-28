import 'package:collabo/core/constants/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppSnackbarType { info, success, error }

/// Consistent feedback messages.
abstract final class AppSnackbar {
  static void show(
    BuildContext context,
    String message, {
    AppSnackbarType type = AppSnackbarType.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colors = Theme.of(context).colorScheme;
    final (IconData icon, Color color) = switch (type) {
      AppSnackbarType.info => (Icons.info_outline_rounded, colors.secondary),
      AppSnackbarType.success => (Icons.check_circle_outline_rounded, colors.tertiary),
      AppSnackbarType.error => (Icons.error_outline_rounded, colors.error),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: <Widget>[
              Icon(icon, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(message)),
            ],
          ),
          action: (actionLabel != null && onAction != null)
              ? SnackBarAction(label: actionLabel, onPressed: onAction)
              : null,
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message, type: AppSnackbarType.success);

  static void error(BuildContext context, String message) =>
      show(context, message, type: AppSnackbarType.error);

  static void info(BuildContext context, String message) =>
      show(context, message);
}
