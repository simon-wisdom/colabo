import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// The Colabo logo mark, name and tagline.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96, this.showTagline = true});

  final double size;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.hub_rounded, size: size * 0.5, color: colors.primary),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Colabo', style: context.text.displaySmall),
        if (showTagline) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Connect. Create. Collaborate.',
            style: context.text.bodyLarge?.copyWith(color: context.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
