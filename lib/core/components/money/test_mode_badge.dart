import 'package:collabo/core/config/env.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// "Test mode" label. Shown on money screens while mock data is used, so mock
/// money is never mistaken for real money.
class TestModeBadge extends StatelessWidget {
  const TestModeBadge({super.key, this.visible});

  /// Overrides the build setting. Used by tests and the gallery.
  final bool? visible;

  @override
  Widget build(BuildContext context) {
    if (!(visible ?? Env.isTestMode)) return const SizedBox.shrink();
    final accent = context.accent;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        'Test mode',
        style: context.text.labelMedium?.copyWith(color: accent),
      ),
    );
  }
}
