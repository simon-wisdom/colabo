import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/cards/poll_card.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/components/layout/section_header.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/result/async_state.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/features/polls/viewmodels/polls_dev_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// TEMPORARY developer screen: try the poll screens with mock polls before
/// Groups and Spaces exist. Debug builds only. Removed before release.
class PollsDevScreen extends StatelessWidget {
  const PollsDevScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PollsDevViewModel>(
      create: (context) => PollsDevViewModel(pollRepository: context.read<PollRepository>())..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _open(BuildContext context, String path) async {
    final vm = context.read<PollsDevViewModel>();
    await context.push<Object?>(path);
    await vm.load();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PollsDevViewModel>();
    return AppScaffold(
      title: 'Polls (dev)',
      body: RefreshIndicator(
        onRefresh: vm.load,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            PrimaryButton(
              label: 'Create group poll',
              icon: Icons.add_rounded,
              onPressed: () => _open(
                context,
                AppRoutes.pollCreatePath(
                  targetType: PollTargetType.group,
                  targetId: PollsDevViewModel.groupId,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            PrimaryButton(
              label: 'Create space poll',
              icon: Icons.add_rounded,
              onPressed: () => _open(
                context,
                AppRoutes.pollCreatePath(
                  targetType: PollTargetType.space,
                  targetId: PollsDevViewModel.spaceId,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Group g1', padding: EdgeInsets.zero),
            const SizedBox(height: AppSpacing.sm),
            _PollList(state: vm.groupPolls, onRetry: vm.load),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Space s1', padding: EdgeInsets.zero),
            const SizedBox(height: AppSpacing.sm),
            _PollList(state: vm.spacePolls, onRetry: vm.load),
          ],
        ),
      ),
    );
  }
}

class _PollList extends StatelessWidget {
  const _PollList({required this.state, required this.onRetry});

  final AsyncState<List<Poll>> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: state.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
        empty: () => const Text('No polls yet'),
        failure: (message) => TextButton(onPressed: onRetry, child: Text('$message Tap to retry.')),
        data: (polls) => Column(
          children: <Widget>[
            for (final poll in polls) ...<Widget>[
              PollCard(
                question: poll.question,
                totalVotes: poll.totalVotes,
                imageUrl: poll.mainImage?.url,
                closesAt: poll.closesAt,
                isClosed: poll.status != PollStatus.open,
                isPaid: poll.voteType == VoteType.paid,
                pricePerVote: poll.pricePerVote,
                hasVoted: poll.myVoteCount > 0,
                onTap: () async {
                  await context.push<Object?>(AppRoutes.pollDetailPath(poll.id));
                  if (context.mounted) await context.read<PollsDevViewModel>().load();
                },
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}
