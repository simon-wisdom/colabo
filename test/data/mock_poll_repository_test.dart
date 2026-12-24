import 'dart:convert';
import 'dart:io';

import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/models/poll_draft.dart';
import 'package:collabo/data/models/poll_option_draft.dart';
import 'package:collabo/data/repositories/mock/mock_poll_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';
import 'package:collabo/data/repositories/mock/mock_wallet_state.dart';
import 'package:collabo/data/services/storage_service.dart';
import 'package:collabo/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  late MockUserStore store;
  late MockWalletState wallet;
  late MockPollRepository repo;

  final now = DateTime.utc(2026, 11, 30);

  Future<void> signIn() async {
    final user = User(
      id: 'u_me',
      phoneNumber: '+2348000000000',
      displayName: 'Me',
      username: 'me',
      interests: const <String>[],
      followerCount: 0,
      followingCount: 0,
      createdAt: now,
    );
    await store.save(user);
    await store.setCurrent(user.phoneNumber);
  }

  MockPollRepository buildRepo(MockWalletState w) {
    return MockPollRepository(
      store: store,
      wallet: w,
      loadSeed: seedPollsFromFile,
      latency: Duration.zero,
      clock: () => now,
    );
  }

  setUp(() async {
    store = MockUserStore(InMemoryKeyValueStorage());
    wallet = MockWalletState();
    repo = buildRepo(wallet);
    await signIn();
  });

  Matcher validationError() => throwsA(
        isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.validation),
      );

  PollDraft draft({
    String question = 'Best snack?',
    List<String> options = const <String>['Chips', 'Cake'],
    DateTime? closesAt,
    VoteType voteType = VoteType.free,
    Money? price,
    int votesPerUser = 1,
    PollTargetType type = PollTargetType.group,
  }) {
    return PollDraft(
      targetType: type,
      targetId: 'g1',
      question: question,
      options: options.map((t) => PollOptionDraft(text: t)).toList(),
      allowsMultiple: false,
      closesAt: closesAt ?? DateTime.utc(2026, 12, 15),
      voteType: voteType,
      pricePerVote: price,
      votesPerUser: votesPerUser,
    );
  }

  test('the seed file parses into polls', () {
    final raw = File('assets/mock_data/polls.json').readAsStringSync();
    final polls = (jsonDecode(raw) as List<dynamic>)
        .map((json) => Poll.fromJson(json as Map<String, dynamic>))
        .toList();
    expect(polls.map((p) => p.id), <String>['p1', 'p2', 'p3', 'p4']);
  });

  group('reading', () {
    test('a group lists its polls, newest first', () async {
      final page = await repo.getPolls(targetType: PollTargetType.group, targetId: 'g1');
      expect(page.items.map((p) => p.id), <String>['p2', 'p1', 'p3']);
      expect(page.hasMore, isFalse);
    });

    test('a space lists its own polls', () async {
      final page = await repo.getPolls(targetType: PollTargetType.space, targetId: 's1');
      expect(page.items.map((p) => p.id), <String>['p4']);
    });

    test('a poll past its closing time is closed', () async {
      expect((await repo.getPoll('p3')).status, PollStatus.closed);
      expect((await repo.getPoll('p1')).status, PollStatus.open);
    });

    test('an unknown poll is not found', () async {
      await expectLater(
        repo.getPoll('nope'),
        throwsA(isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.notFound)),
      );
    });
  });

  group('free voting', () {
    test('counts the vote and updates the percentages', () async {
      final poll = await repo.voteFree(pollId: 'p1', optionIds: <String>['p1_o1']);

      expect(poll.totalVotes, 61);
      expect(poll.options.first.voteCount, 13);
      expect(poll.options.first.votePercentage, 21.3);
      expect(poll.myVoteCount, 1);
      expect(poll.myVotedOptionIds, <String>['p1_o1']);
    });

    test('a second vote on a one-vote poll is refused', () async {
      await repo.voteFree(pollId: 'p1', optionIds: <String>['p1_o1']);
      await expectLater(
        repo.voteFree(pollId: 'p1', optionIds: <String>['p1_o2']),
        validationError(),
      );
    });

    test('bad selections are refused', () async {
      await expectLater(repo.voteFree(pollId: 'p1', optionIds: <String>[]), validationError());
      await expectLater(
        repo.voteFree(pollId: 'p1', optionIds: <String>['p1_o1', 'p1_o2']),
        validationError(),
      );
      await expectLater(
        repo.voteFree(pollId: 'p1', optionIds: <String>['nope']),
        validationError(),
      );
    });

    test('a closed poll cannot be voted on', () async {
      await expectLater(
        repo.voteFree(pollId: 'p3', optionIds: <String>['p3_o1']),
        validationError(),
      );
    });

    test('a paid poll cannot be voted on for free', () async {
      await expectLater(
        repo.voteFree(pollId: 'p2', optionIds: <String>['p2_o1']),
        validationError(),
      );
    });

    test('a multiple-answer poll allows up to its vote limit', () async {
      await repo.voteFree(pollId: 'p4', optionIds: <String>['p4_o1', 'p4_o2']);
      final poll = await repo.voteFree(pollId: 'p4', optionIds: <String>['p4_o3']);
      expect(poll.myVoteCount, 3);
      await expectLater(
        repo.voteFree(pollId: 'p4', optionIds: <String>['p4_o4']),
        validationError(),
      );
    });

    test('the same answer twice in one vote is refused', () async {
      await expectLater(
        repo.voteFree(pollId: 'p4', optionIds: <String>['p4_o1', 'p4_o1']),
        validationError(),
      );
    });
  });

  group('paid voting', () {
    test('the quote comes from the server numbers', () async {
      final quote = await repo.getVoteQuote(
        pollId: 'p2',
        optionIds: <String>['p2_o1', 'p2_o2'],
      );
      expect(quote.price.kobo, 20000);
      expect(quote.fee.kobo, 2000);
      expect(quote.total.kobo, 22000);
    });

    test('a free poll has no quote', () async {
      await expectLater(
        repo.getVoteQuote(pollId: 'p1', optionIds: <String>['p1_o1']),
        validationError(),
      );
    });

    test('paying charges the wallet, counts the vote and returns a receipt', () async {
      final receipt = await repo.confirmPaidVote(
        pollId: 'p2',
        optionIds: <String>['p2_o1', 'p2_o2'],
      );

      expect(receipt.status, PaymentStatus.successful);
      expect(receipt.total.kobo, 22000);
      expect(receipt.reference, isNotEmpty);
      expect(wallet.balance.kobo, 478000);
      expect(wallet.transactions.single.type, TransactionType.votePayment);
      expect(wallet.transactions.single.pollId, 'p2');
      expect((await repo.getPoll('p2')).totalVotes, 302);
    });

    test('the vote limit is enforced', () async {
      await repo.confirmPaidVote(
        pollId: 'p2',
        optionIds: <String>['p2_o1', 'p2_o2', 'p2_o3'],
      );
      await repo.confirmPaidVote(pollId: 'p2', optionIds: <String>['p2_o1', 'p2_o2']);

      await expectLater(
        repo.confirmPaidVote(pollId: 'p2', optionIds: <String>['p2_o3']),
        validationError(),
      );
      expect(wallet.balance.kobo, 500000 - 33000 - 22000);
    });

    test('a low balance is refused and nothing changes', () async {
      final poor = MockWalletState(balance: const Money(5000));
      final poorRepo = buildRepo(poor);

      await expectLater(
        poorRepo.confirmPaidVote(pollId: 'p2', optionIds: <String>['p2_o1']),
        throwsA(
          isA<ApiException>().having(
            (e) => e.details?['code'],
            'code',
            'insufficient_balance',
          ),
        ),
      );
      expect(poor.balance.kobo, 5000);
      expect(poor.transactions, isEmpty);
      expect((await poorRepo.getPoll('p2')).totalVotes, 300);
    });
  });

  group('creating', () {
    test('a free poll is created with new answer ids', () async {
      final poll = await repo.createPoll(draft());

      expect(poll.id, 'p_new1');
      expect(poll.options.map((o) => o.id), <String>['p_new1_o1', 'p_new1_o2']);
      expect(poll.canEdit, isTrue);
      expect(poll.voteType, VoteType.free);
      expect(poll.pricePerVote, isNull);

      final page = await repo.getPolls(targetType: PollTargetType.group, targetId: 'g1');
      expect(page.items.first.id, 'p_new1');
    });

    test('a paid poll gets its fee and total from the server', () async {
      final poll = await repo.createPoll(
        draft(voteType: VoteType.paid, price: const Money(20000), votesPerUser: 3),
      );

      expect(poll.pricePerVote!.kobo, 20000);
      expect(poll.feePerVote!.kobo, 2000);
      expect(poll.totalPerVote!.kobo, 22000);
      expect(poll.votesPerUser, 3);
    });

    test('bad drafts are refused', () async {
      await expectLater(repo.createPoll(draft(question: '  ')), validationError());
      await expectLater(repo.createPoll(draft(options: <String>['Only one'])), validationError());
      await expectLater(
        repo.createPoll(draft(closesAt: DateTime.utc(2026, 11, 1))),
        validationError(),
      );
      await expectLater(repo.createPoll(draft(voteType: VoteType.paid)), validationError());
      await expectLater(
        repo.createPoll(draft(voteType: VoteType.paid, price: const Money(1000))),
        validationError(),
      );
      await expectLater(repo.createPoll(draft(votesPerUser: 11)), validationError());
    });

    test('the publish preview shows the fee and proceeds', () async {
      final preview = await repo.getPublishPreview(pricePerVote: const Money(20000));
      expect(preview.feePerVote.kobo, 2000);
      expect(preview.estimatedProceedsPerVote!.kobo, 18000);

      await expectLater(
        repo.getPublishPreview(pricePerVote: const Money(100)),
        validationError(),
      );
    });
  });

  group('editing', () {
    test('the creator can edit a poll with no votes', () async {
      final created = await repo.createPoll(draft());
      final updated = await repo.updatePoll(created.id, draft(question: 'Best drink?'));

      expect(updated.id, created.id);
      expect(updated.question, 'Best drink?');
    });

    test('a poll with votes cannot be edited', () async {
      final created = await repo.createPoll(draft());
      await repo.voteFree(pollId: created.id, optionIds: <String>[created.options.first.id]);

      await expectLater(repo.updatePoll(created.id, draft()), validationError());
      expect((await repo.getPoll(created.id)).canEdit, isFalse);
    });

    test('only the creator can edit', () async {
      await expectLater(repo.updatePoll('p1', draft()), validationError());
    });
  });
}
