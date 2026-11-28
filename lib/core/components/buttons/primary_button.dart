import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Main action: Submit, Continue, Create, Send.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.expanded = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isDisabled;

  /// Fills the available width. Set to false inside a Row.
  final bool expanded;

  /// A shorter button for use inside cards.
  final bool compact;

  bool get _enabled => onPressed != null && !isLoading && !isDisabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Widget content = isLoading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: colors.onPrimary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          );

    final button = FilledButton(
      onPressed: _enabled ? onPressed : null,
      style: (isLoading || compact)
          ? FilledButton.styleFrom(
              minimumSize: compact ? const Size(0, 40) : null,
              padding: compact
                  ? const EdgeInsets.symmetric(horizontal: AppSpacing.lg)
                  : null,
              disabledBackgroundColor: isLoading ? colors.primary : null,
              disabledForegroundColor: isLoading ? colors.onPrimary : null,
            )
          : null,
      child: content,
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
