import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/core/components/money/fee_summary.dart';
import 'package:collabo/core/components/money/test_mode_badge.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:collabo/data/models/poll_publish_preview.dart';
import 'package:flutter/material.dart';

/// The confirmation step before a poll is published or saved. For paid polls
/// it shows the price and fee returned by the server, so the creator
/// understands the cost before publishing.
class PollPublishSummary extends StatelessWidget {
  const PollPublishSummary({
    required this.question,
    required this.optionCount,
    required this.closesAt,
    required this.votesPerUser,
    required this.onConfirm,
    required this.onCancel,
    super.key,
    this.preview,
    this.pricePerVote,
    this.confirmLabel = 'Publish poll',
  });

  final String question;
  final int optionCount;
  final DateTime closesAt;
  final int votesPerUser;

  /// Set for paid polls: the fees from the server.
  final PollPublishPreview? preview;
  final Money? pricePerVote;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final fees = preview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(question, style: context.text.titleMedium),
        const SizedBox(height: AppSpacing.md),
        _InfoRow(label: 'Answers', value: '$optionCount options'),
        _InfoRow(label: 'Closes', value: '${formatEventDate(closesAt)} · ${formatTime(closesAt)}'),
        _InfoRow(label: 'Votes per person', value: '$votesPerUser'),
        _InfoRow(label: 'Voting', value: fees == null ? 'Free' : 'Paid'),
        if (fees != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          const TestModeBadge(),
          const SizedBox(height: AppSpacing.sm),
          if (fees.estimatedProceedsPerVote != null)
            FeeSummary(
              price: fees.pricePerVote,
              fee: fees.feePerVote,
              total: fees.estimatedProceedsPerVote!,
              priceLabel: 'Price per vote',
              feeLabel: 'Colabo fee per vote',
              totalLabel: 'You receive per vote',
            )
          else
            Text(
              'A Colabo fee of ${fees.feePerVote.kobo ~/ 100} naira is taken from each vote.',
              style: context.text.bodyMedium?.copyWith(color: context.muted),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Earnings are paid to your personal Colabo wallet after fees and checks.',
            style: context.text.bodySmall?.copyWith(color: context.muted),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            Expanded(child: SecondaryButton(label: 'Back to edit', onPressed: onCancel)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: PrimaryButton(label: confirmLabel, onPressed: onConfirm)),
          ],
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(label, style: context.text.bodyMedium?.copyWith(color: context.muted)),
          ),
          Text(value, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
