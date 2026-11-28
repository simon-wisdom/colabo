import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Puts a count badge (or a dot) on top of [child]. Hidden when the count is 0.
class NotificationBadge extends StatelessWidget {
  const NotificationBadge({
    required this.child,
    required this.count,
    super.key,
    this.showDot = false,
  });

  final Widget child;
  final int count;

  /// Shows a small dot when the count is 0.
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    if (count <= 0 && !showDot) return child;
    final colors = context.colors;
    return Badge(
      label: count > 0 ? Text(count > 99 ? '99+' : '$count') : null,
      smallSize: 10,
      backgroundColor: colors.primary,
      textColor: colors.onPrimary,
      child: child,
    );
  }
}
