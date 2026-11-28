import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/number_format.dart';
import 'package:flutter/material.dart';

/// One poll answer with a progress bar. Used to vote and to show results.
/// [percentage] (0 to 100) and [voteCount] come from the server.
class PollOptionBar extends StatelessWidget {
  const PollOptionBar({
    required this.text,
    super.key,
    this.percentage = 0,
    this.voteCount,
    this.imageUrl,
    this.isSelected = false,
    this.showResults = true,
    this.onTap,
  });

  final String text;
  final double percentage;
  final int? voteCount;
  final String? imageUrl;
  final bool isSelected;

  /// Hides the percentage and bar when results are not visible yet.
  final bool showResults;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.md);
    final fraction = (percentage / 100).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: radius,
        border: Border.all(
          color: isSelected ? colors.primary : colors.outline,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: <Widget>[
            if (showResults)
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fraction,
                  child: ColoredBox(color: colors.primary.withValues(alpha: 0.22)),
                ),
              ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      if (imageUrl != null) ...<Widget>[
                        AppImage(
                          url: imageUrl,
                          width: 44,
                          height: 44,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(child: Text(text, style: context.text.bodyLarge)),
                      if (isSelected) ...<Widget>[
                        Icon(Icons.check_circle_rounded, color: colors.primary),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      if (showResults)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text('${percentage.round()}%', style: context.text.labelLarge),
                            if (voteCount != null)
                              Text(
                                '${formatCount(voteCount!)} votes',
                                style: context.text.bodySmall?.copyWith(color: context.muted),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
