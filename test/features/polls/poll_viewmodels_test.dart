import 'package:collabo/app/di.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/repositories/mock/mock_wallet_state.dart';
import 'package:collabo/features/polls/viewmodels/paid_vote_viewmodel.dart';
import 'package:collabo/features/polls/viewmodels/poll_detail_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDependencies deps;
  late MockWalletState wallet;

  setUp(() async {
    wallet = MockWalletState();
    deps = await buildSignedInDependencies(wallet: wallet);
  });

  tearDown(() => deps.dispose());

  PollDetailViewModel detail(String id) {
    return PollDetailViewModel(pollId: id, pollRepository: deps.pollRepository);
  }

  PaidVoteViewModel paid(List<String> optionIds) {
    return PaidVoteViewModel(
      pollId: 'p2',
      optionIds: optionIds,
      pollRepository: deps.pollRepository,
    );
  }

  group('PollDetailViewModel', () {
    test('loads the poll', () async {
      final vm = detail('p1');
      expect(vm.state.isLoading, isTrue);
      await vm.load();

      expect(vm.state.hasData, isTrue);
      expect(vm.isOpen, isTrue);
      expect(vm.canVote, isTrue);
      expect(vm.remainingVotes, 1);
      vm.dispose();
    });

    test('an unknown poll fails with a message', () async {
      final vm = detail('nope');
      await vm.load();
      expect(vm.state.isFailure, isTrue);
      vm.dispose();
    });

    test('a single-answer poll keeps one selection', () async {
      final vm = detail('p1');
      await vm.load();

      vm.toggleOption('p1_o1');
      vm.toggleOption('p1_o2');
      expect(vm.selectedOptionIds, <String>{'p1_o2'});
      vm.dispose();
    });

    test('a multiple-answer poll toggles up to the votes left', () async {
      final vm = detail('p4');
      await vm.load();

      vm.toggleOption('p4_o1');
      vm.toggleOption('p4_o2');
      vm.toggleOption('p4_o3');
      vm.toggleOption('p4_o4');
      expect(vm.selectedOptionIds, hasLength(3));

      vm.toggleOption('p4_o1');
      expect(vm.selectedOptionIds, hasLength(2));
      vm.dispose();
    });

    test('voting on a free poll updates the results and stops further votes', () async {
      final vm = detail('p1');
      await vm.load();
      vm.toggleOption('p1_o2');

      expect(vm.canSubmit, isTrue);
      expect(await vm.voteFree(), isTrue);

      expect(vm.poll!.totalVotes, 61);
      expect(vm.selectedOptionIds, isEmpty);
      expect(vm.canVote, isFalse);
      vm.toggleOption('p1_o1');
      expect(vm.selectedOptionIds, isEmpty);
      vm.dispose();
    });

    test('a closed poll cannot be voted on', () async {
      final vm = detail('p3');
      await vm.load();

      expect(vm.isOpen, isFalse);
      expect(vm.canVote, isFalse);
      vm.toggleOption('p3_o1');
      expect(vm.canSubmit, isFalse);
      vm.dispose();
    });

    test('a paid poll is flagged as paid and is not voted on here', () async {
      final vm = detail('p2');
      await vm.load();
      vm.toggleOption('p2_o1');

      expect(vm.isPaid, isTrue);
      expect(await vm.voteFree(), isFalse);
      expect(vm.poll!.totalVotes, 300);
      vm.dispose();
    });
  });

  group('PaidVoteViewModel', () {
    test('loads the quote from the server', () async {
      final vm = paid(<String>['p2_o1']);
      expect(vm.stage, PaidVoteStage.loadingQuote);
      await vm.load();

      expect(vm.stage, PaidVoteStage.ready);
      expect(vm.quote!.total, const Money(11000));
      expect(vm.selectedOptions.single.text, 'Ada on stage');
      vm.dispose();
    });

    test('success is shown only after the receipt', () async {
      final vm = paid(<String>['p2_o1']);
      await vm.load();
      expect(vm.receipt, isNull);

      await vm.confirm();

      expect(vm.stage, PaidVoteStage.success);
      expect(vm.receipt!.status, PaymentStatus.successful);
      expect(wallet.balance.kobo, 489000);
      vm.dispose();
    });

    test('a low balance keeps the vote unconfirmed and says why', () async {
      final poor = MockWalletState(balance: const Money(100));
      final poorDeps = await buildSignedInDependencies(wallet: poor);
      final vm = PaidVoteViewModel(
        pollId: 'p2',
        optionIds: <String>['p2_o1'],
        pollRepository: poorDeps.pollRepository,
      );
      await vm.load();
      await vm.confirm();

      expect(vm.stage, PaidVoteStage.ready);
      expect(vm.receipt, isNull);
      expect(vm.insufficientBalance, isTrue);
      expect(vm.errorMessage, contains('balance'));
      expect(poor.balance.kobo, 100);
      vm.dispose();
      poorDeps.dispose();
    });

    test('a bad selection fails to load', () async {
      final vm = paid(<String>['nope']);
      await vm.load();

      expect(vm.stage, PaidVoteStage.failed);
      expect(vm.errorMessage, isNotNull);
      vm.dispose();
    });

    test('confirm does nothing before the quote is ready', () async {
      final vm = paid(<String>['p2_o1']);
      await vm.confirm();

      expect(vm.stage, PaidVoteStage.loadingQuote);
      expect(wallet.balance.kobo, 500000);
      vm.dispose();
    });
  });
}
