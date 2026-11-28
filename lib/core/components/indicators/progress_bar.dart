import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// A rounded progress bar. [value] is from 0 to 1.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    required this.value,
    super.key,
    this.height = 8,
    this.color,
    this.label,
    this.valueLabel,
  });

  final double value;
  final double height;

  /// Defaults to Electric Purple. Use Lime for success and financial progress.
  final Color? color;
  final String? label;
  final String? valueLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: colors.outline,
        color: color ?? colors.primary,
      ),
    );
    if (label == null && valueLabel == null) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (label != null) Expanded(child: Text(label!, style: context.text.bodySmall)),
            if (valueLabel != null) Text(valueLabel!, style: context.text.labelMedium),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        bar,
      ],
    );
  }
}
