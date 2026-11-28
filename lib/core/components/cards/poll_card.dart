import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/components/money/money_text.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:collabo/core/utils/number_format.dart';
import 'package:flutter/material.dart';

/// A poll preview for lists, feeds and chat. Votes, status and price come from
/// the server.
class PollCard extends StatelessWidget {
  const PollCard({
    required this.question,
    required this.totalVotes,
    super.key,
    this.imageUrl,
    this.closesAt,
    this.isClosed = false,
    this.isPaid = false,
    this.pricePerVote,
    this.hasVoted = false,
    this.onTap,
    this.clock,
  });

  final String question;
  final int totalVotes;
  final String? imageUrl;
  final DateTime? closesAt;
  final bool isClosed;
  final bool isPaid;
  final Money? pricePerVote;
  final bool hasVoted;
  final VoidCallback? onTap;

  /// Replaces the real clock. Used by tests.
  final DateTime Function()? clock;

  String? _status() {
    if (isClosed) return 'Closed';
    if (closesAt == null) return null;
    final now = (clock ?? DateTime.now)();
    return formatTimeLeft(closesAt!.difference(now));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = _status();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _Tag(
                    label: isPaid ? 'Paid' : 'Free',
                    color: isPaid ? colors.tertiary : colors.primary,
                  ),
                  if (isPaid && pricePerVote != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.sm),
                    MoneyText(pricePerVote!, style: context.text.labelMedium),
                    Text(' / vote', style: context.text.bodySmall?.copyWith(color: context.muted)),
                  ],
                  const Spacer(),
                  if (status != null)
                    Text(status, style: context.text.labelMedium?.copyWith(color: context.muted)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(question, style: context.text.titleMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
              if (imageUrl != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: AppImage(
                    url: imageUrl,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Icon(Icons.how_to_vote_outlined, size: 16, color: context.muted),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${formatCount(totalVotes)} votes',
                    style: context.text.bodySmall?.copyWith(color: context.muted),
                  ),
                  const Spacer(),
                  if (hasVoted) ...<Widget>[
                    Icon(Icons.check_circle_rounded, size: 16, color: colors.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Text('Voted', style: context.text.labelMedium),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(label, style: context.text.labelMedium),
    );
  }
}
