import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// An icon-only button. [tooltip] is required so it is readable by screen readers.
class IconActionButton extends StatelessWidget {
  const IconActionButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    super.key,
    this.size = 44,
    this.isFilled = false,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;

  /// Draws a card-coloured circle behind the icon.
  final bool isFilled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: Size.square(size),
        backgroundColor: isFilled ? colors.surface : null,
        foregroundColor: color ?? colors.onSurface,
      ),
    );
  }
}
