import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/icon_action_button.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/cards/poll_option_bar.dart';
import 'package:collabo/core/components/feedback/app_snackbar.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/components/states/async_state_view.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:collabo/core/utils/number_format.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/core/components/money/money_text.dart';
import 'package:collabo/features/polls/viewmodels/poll_detail_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// One poll: vote and see the results. Results and counts come from the server.
class PollDetailScreen extends StatelessWidget {
  const PollDetailScreen({required this.pollId, super.key});

  final String pollId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PollDetailViewModel>(
      create: (context) => PollDetailViewModel(
        pollId: pollId,
        pollRepository: context.read<PollRepository>(),
      )..load(),
      child: const _PollDetailView(),
    );
  }
}

class _PollDetailView extends StatelessWidget {
  const _PollDetailView();

  Future<void> _edit(BuildContext context, Poll poll) async {
    final vm = context.read<PollDetailViewModel>();
    await context.push<Poll>(AppRoutes.pollCreatePath(
      targetType: poll.targetType,
      targetId: poll.targetId,
      pollId: poll.id,
    ));
    await vm.load(silent: true);
  }

  Future<void> _submit(BuildContext context, PollDetailViewModel vm) async {
    if (vm.isPaid) {
      await context.push<bool>(AppRoutes.pollVotePath(vm.pollId, vm.selectedOptionIds.toList()));
      await vm.load(silent: true);
      return;
    }
    final ok = await vm.voteFree();
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Vote recorded');
    } else if (vm.errorMessage != null) {
      AppSnackbar.error(context, vm.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PollDetailViewModel>();
    final poll = vm.poll;
    return AppScaffold(
      title: 'Poll',
      actions: <Widget>[
        if (poll != null && poll.canEdit)
          IconActionButton(
            icon: Icons.edit_outlined,
            tooltip: 'Edit poll',
            onPressed: () => _edit(context, poll),
          ),
      ],
      bottomNavigationBar: (poll != null && vm.canVote)
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: PrimaryButton(
                  label: vm.isPaid ? 'Continue to pay' : 'Vote',
                  isLoading: vm.isVoting,
                  onPressed: vm.canSubmit ? () => _submit(context, vm) : null,
                ),
              ),
            )
          : null,
      body: AsyncStateView<Poll>(
        state: vm.state,
        onRetry: vm.load,
        builder: (context, poll) => RefreshIndicator(
          onRefresh: () => vm.load(silent: true),
          child: _Content(poll: poll, vm: vm),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.poll, required this.vm});

  final Poll poll;
  final PollDetailViewModel vm;

  String _status() {
    if (!vm.isOpen) return 'This poll has closed.';
    if (poll.myVoteCount == 0) return 'Pick an answer and vote.';
    if (vm.remainingVotes == 0) return 'You have voted. Thank you!';
    final left = vm.remainingVotes;
    return 'You have $left ${left == 1 ? 'vote' : 'votes'} left.';
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = poll.voteType == VoteType.paid;
    final timeLeft = vm.isOpen ? formatTimeLeft(poll.closesAt.difference(DateTime.now())) : 'Closed';
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        Row(
          children: <Widget>[
            _Tag(label: isPaid ? 'Paid' : 'Free'),
            if (isPaid && poll.pricePerVote != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              MoneyText(poll.pricePerVote!, style: context.text.labelMedium),
              Text(' / vote', style: context.text.bodySmall?.copyWith(color: context.muted)),
            ],
            const Spacer(),
            Text(timeLeft, style: context.text.labelMedium?.copyWith(color: context.muted)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(poll.question, style: context.text.headlineSmall),
        if (poll.description != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(poll.description!, style: context.text.bodyLarge?.copyWith(color: context.muted)),
        ],
        if (poll.mainImage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: AppImage(
              url: poll.mainImage!.url,
              localPath: poll.mainImage!.localPath,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        for (final option in poll.options) ...<Widget>[
          PollOptionBar(
            text: option.text,
            percentage: option.votePercentage,
            voteCount: option.voteCount,
            imageUrl: option.image?.url,
            isSelected: vm.selectedOptionIds.contains(option.id) ||
                poll.myVotedOptionIds.contains(option.id),
            onTap: vm.canVote ? () => vm.toggleOption(option.id) : null,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${formatCount(poll.totalVotes)} votes',
          style: context.text.bodyMedium?.copyWith(color: context.muted),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(_status(), style: context.text.bodyMedium),
        if (poll.allowsMultiple && vm.canVote)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              'You can pick more than one answer.',
              style: context.text.bodySmall?.copyWith(color: context.muted),
            ),
          ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isPaid = label == 'Paid';
    final color = isPaid ? context.colors.tertiary : context.colors.primary;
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
