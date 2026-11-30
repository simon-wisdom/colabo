import 'package:collabo/core/config/env.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// A small note that explains the mock behaviour. Hidden when the real
/// backend is used.
class MockModeHint extends StatelessWidget {
  const MockModeHint({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    if (!Env.isTestMode) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.science_outlined, size: 18, color: context.accent),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: context.text.bodySmall)),
        ],
      ),
    );
  }
}
