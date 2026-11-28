import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Flame icon with the current streak. Greyed out when [isActive] is false.
class StreakIndicator extends StatelessWidget {
  const StreakIndicator({
    required this.count,
    super.key,
    this.isActive = true,
    this.compact = false,
    this.onTap,
  });

  final int count;
  final bool isActive;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final iconColor = isActive ? colors.tertiary : colors.onSurfaceVariant;
    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: compact ? AppSpacing.xs : AppSpacing.sm - 2,
      ),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.local_fire_department_rounded, size: compact ? 18 : 22, color: iconColor),
          const SizedBox(width: AppSpacing.xs),
          Text('$count', style: context.text.labelLarge),
        ],
      ),
    );
    return Semantics(
      label: '$count day streak',
      button: onTap != null,
      child: onTap == null ? pill : GestureDetector(onTap: onTap, child: pill),
    );
  }
}
