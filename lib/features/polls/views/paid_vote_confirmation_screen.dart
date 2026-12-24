import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/components/money/fee_summary.dart';
import 'package:collabo/core/components/money/money_text.dart';
import 'package:collabo/core/components/money/test_mode_badge.dart';
import 'package:collabo/core/components/states/error_state.dart';
import 'package:collabo/core/components/states/loading_state.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:collabo/core/utils/money_format.dart';
import 'package:collabo/data/models/vote_receipt.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/features/polls/viewmodels/paid_vote_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Confirm and pay for a vote from the wallet, then show the receipt. Pops with
/// true after a confirmed vote.
class PaidVoteConfirmationScreen extends StatelessWidget {
  const PaidVoteConfirmationScreen({
    required this.pollId,
    required this.optionIds,
    super.key,
  });

  final String pollId;
  final List<String> optionIds;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PaidVoteViewModel>(
      create: (context) => PaidVoteViewModel(
        pollId: pollId,
        optionIds: optionIds,
        pollRepository: context.read<PollRepository>(),
      )..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PaidVoteViewModel>();
    return PopScope(
      canPop: vm.stage != PaidVoteStage.paying,
      child: AppScaffold(
        title: vm.stage == PaidVoteStage.success ? 'Receipt' : 'Confirm your vote',
        body: switch (vm.stage) {
          PaidVoteStage.loadingQuote => const LoadingState(message: 'Getting the price'),
          PaidVoteStage.failed => ErrorState(message: vm.errorMessage, onRetry: vm.load),
          PaidVoteStage.success => _Receipt(receipt: vm.receipt!, vm: vm),
          PaidVoteStage.ready || PaidVoteStage.paying => _Confirm(vm: vm),
        },
      ),
    );
  }
}

class _Confirm extends StatelessWidget {
  const _Confirm({required this.vm});

  final PaidVoteViewModel vm;

  @override
  Widget build(BuildContext context) {
    final quote = vm.quote!;
    final paying = vm.stage == PaidVoteStage.paying;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(vm.poll?.question ?? '', style: context.text.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text('Your answer', style: context.text.labelMedium?.copyWith(color: context.muted)),
          const SizedBox(height: AppSpacing.xs),
          for (final option in vm.selectedOptions)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: <Widget>[
                  Icon(Icons.check_circle_rounded, size: 18, color: context.colors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(option.text, style: context.text.bodyLarge)),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          const TestModeBadge(),
          const SizedBox(height: AppSpacing.sm),
          FeeSummary(
            price: quote.price,
            fee: quote.fee,
            total: quote.total,
            priceLabel: 'Price',
            quantity: quote.optionIds.length,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Paid from your Colabo wallet. You are only charged when the payment is confirmed.',
            style: context.text.bodySmall?.copyWith(color: context.muted),
          ),
          if (vm.errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              vm.errorMessage!,
              style: context.text.bodyMedium?.copyWith(color: context.colors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          if (vm.insufficientBalance) ...<Widget>[
            PrimaryButton(
              label: 'Fund wallet',
              icon: Icons.account_balance_wallet_outlined,
              onPressed: () => context.go(AppRoutes.wallet),
            ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(label: 'Try again', onPressed: paying ? null : vm.confirm),
          ] else
            PrimaryButton(
              label: 'Pay ${formatNaira(quote.total)} and vote',
              isLoading: paying,
              onPressed: vm.confirm,
            ),
        ],
      ),
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.receipt, required this.vm});

  final VoteReceipt receipt;
  final PaidVoteViewModel vm;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: <Widget>[
          const SizedBox(height: AppSpacing.lg),
          Icon(Icons.check_circle_rounded, size: 72, color: context.success),
          const SizedBox(height: AppSpacing.md),
          Text('Vote confirmed', style: context.text.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          MoneyText(receipt.total, style: context.text.displaySmall),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: context.colors.outline),
            ),
            child: Column(
              children: <Widget>[
                _Row('Poll', vm.poll?.question ?? ''),
                _Row('Your answer', vm.selectedOptions.map((o) => o.text).join(', ')),
                _Row('Amount paid', formatNaira(receipt.total)),
                _Row('Date', '${formatEventDate(receipt.createdAt)} · ${formatTime(receipt.createdAt)}'),
                _Row('Reference', receipt.reference),
                _Row('Status', 'Successful'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(label: 'Done', onPressed: () => context.pop(true)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 104,
            child: Text(label, style: context.text.bodyMedium?.copyWith(color: context.muted)),
          ),
          Expanded(child: Text(value, style: context.text.bodyMedium, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
