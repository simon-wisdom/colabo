import 'dart:convert';

import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/paged.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/models/poll_draft.dart';
import 'package:collabo/data/models/poll_option.dart';
import 'package:collabo/data/models/poll_publish_preview.dart';
import 'package:collabo/data/models/transaction.dart';
import 'package:collabo/data/models/vote_quote.dart';
import 'package:collabo/data/models/vote_receipt.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';
import 'package:collabo/data/repositories/mock/mock_wallet_state.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Reads the mock polls from assets/mock_data/polls.json.
Future<List<Poll>> loadPollSeedFromAssets() async {
  final raw = await rootBundle.loadString('assets/mock_data/polls.json');
  return (jsonDecode(raw) as List<dynamic>)
      .map((json) => Poll.fromJson(json as Map<String, dynamic>))
      .toList();
}

/// Mock polls. It plays the server: it applies the voting rules, calculates
/// fees and totals, charges the mock wallet and counts votes. The app itself
/// only displays what this returns.
class MockPollRepository implements PollRepository {
  MockPollRepository({
    required this.store,
    required this.wallet,
    this.loadSeed = loadPollSeedFromAssets,
    this.latency = const Duration(milliseconds: 500),
    this.feePercent = 10,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const int minPriceKobo = 5000;
  static const int maxPriceKobo = 10000000;

  final MockUserStore store;
  final MockWalletState wallet;
  final Future<List<Poll>> Function() loadSeed;
  final Duration latency;

  /// The Colabo fee, as a percentage of the price per vote.
  final int feePercent;
  final DateTime Function() _clock;

  List<Poll>? _polls;
  int _counter = 0;

  Future<void> _wait() {
    return latency == Duration.zero ? Future<void>.value() : Future<void>.delayed(latency);
  }

  Future<List<Poll>> _all() async => _polls ??= List<Poll>.of(await loadSeed());

  Future<String> _meId() async {
    final user = await store.currentUser();
    if (user == null) {
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        message: 'Not signed in',
        statusCode: 401,
      );
    }
    return user.id;
  }

  ApiException _invalid(String message, {Map<String, dynamic>? details}) {
    return ApiException(
      type: ApiErrorType.validation,
      message: message,
      statusCode: 422,
      details: details,
    );
  }

  Future<Poll> _find(String pollId) async {
    final polls = await _all();
    final index = polls.indexWhere((poll) => poll.id == pollId);
    if (index < 0) {
      throw const ApiException(
        type: ApiErrorType.notFound,
        message: 'Poll not found',
        statusCode: 404,
      );
    }
    return polls[index];
  }

  Future<void> _replace(Poll poll) async {
    final polls = await _all();
    final index = polls.indexWhere((p) => p.id == poll.id);
    if (index < 0) {
      polls.add(poll);
    } else {
      polls[index] = poll;
    }
  }

  bool _isClosed(Poll poll) {
    return poll.status != PollStatus.open || !poll.closesAt.isAfter(_clock());
  }

  /// The poll as the signed-in user sees it.
  Poll _view(Poll poll, String meId) {
    final closed = _isClosed(poll);
    return poll.copyWith(
      status: (poll.status == PollStatus.open && closed) ? PollStatus.closed : poll.status,
      canEdit: poll.creatorId == meId && poll.totalVotes == 0 && !closed,
    );
  }

  Money _fee(Money price) => Money((price.kobo * feePercent / 100).round());

  void _validateDraft(PollDraft draft) {
    if (draft.question.trim().isEmpty) throw _invalid('Ask a question for your poll.');
    final options = draft.options.where((o) => o.text.trim().isNotEmpty).toList();
    if (options.length < 2) throw _invalid('Add at least 2 options.');
    if (options.length > 6) throw _invalid('A poll can have at most 6 options.');
    if (!draft.closesAt.isAfter(_clock())) {
      throw _invalid('The closing time must be in the future.');
    }
    if (draft.votesPerUser < 1 || draft.votesPerUser > 10) {
      throw _invalid('Votes per person must be between 1 and 10.');
    }
    if (draft.voteType == VoteType.paid) {
      final price = draft.pricePerVote;
      if (price == null) throw _invalid('Enter the price per vote.');
      if (price.kobo < minPriceKobo || price.kobo > maxPriceKobo) {
        throw _invalid('The price per vote must be between ₦50 and ₦100,000.');
      }
    }
  }

  void _ensureVotable(Poll poll) {
    if (_isClosed(poll)) throw _invalid('This poll has closed.');
  }

  void _validateSelection(Poll poll, List<String> optionIds) {
    if (optionIds.isEmpty) throw _invalid('Choose an answer first.');
    if (optionIds.toSet().length != optionIds.length) {
      throw _invalid('Choose each answer only once.');
    }
    final known = poll.options.map((o) => o.id).toSet();
    if (!optionIds.every(known.contains)) throw _invalid('That answer does not exist.');
    if (!poll.allowsMultiple && optionIds.length != 1) {
      throw _invalid('Choose one answer.');
    }
    if (poll.myVoteCount + optionIds.length > poll.votesPerUser) {
      throw _invalid('You have reached the vote limit for this poll.');
    }
  }

  Poll _applyVotes(Poll poll, List<String> optionIds) {
    final total = poll.totalVotes + optionIds.length;
    final options = poll.options.map((option) {
      final count = option.voteCount + (optionIds.contains(option.id) ? 1 : 0);
      return PollOption(
        id: option.id,
        text: option.text,
        image: option.image,
        voteCount: count,
        votePercentage: total == 0 ? 0.0 : (count * 1000 / total).round() / 10,
      );
    }).toList();
    return poll.copyWith(
      options: options,
      totalVotes: total,
      myVotedOptionIds: <String>{...poll.myVotedOptionIds, ...optionIds}.toList(),
      myVoteCount: poll.myVoteCount + optionIds.length,
    );
  }

  @override
  Future<Poll> getPoll(String pollId) async {
    await _wait();
    final me = await _meId();
    return _view(await _find(pollId), me);
  }

  @override
  Future<Paged<Poll>> getPolls({
    required PollTargetType targetType,
    required String targetId,
    String? cursor,
  }) async {
    await _wait();
    final me = await _meId();
    final matching = (await _all())
        .where((p) => p.targetType == targetType && p.targetId == targetId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Paged<Poll>(
      items: matching.map((p) => _view(p, me)).toList(),
      hasMore: false,
    );
  }

  @override
  Future<PollPublishPreview> getPublishPreview({required Money pricePerVote}) async {
    await _wait();
    if (pricePerVote.kobo < minPriceKobo || pricePerVote.kobo > maxPriceKobo) {
      throw _invalid('The price per vote must be between ₦50 and ₦100,000.');
    }
    final fee = _fee(pricePerVote);
    return PollPublishPreview(
      pricePerVote: pricePerVote,
      feePerVote: fee,
      estimatedProceedsPerVote: Money(pricePerVote.kobo - fee.kobo),
    );
  }

  Poll _fromDraft(PollDraft draft, {required String id, required String creatorId, required DateTime createdAt}) {
    final price = draft.voteType == VoteType.paid ? draft.pricePerVote : null;
    final fee = price == null ? null : _fee(price);
    final cleaned = draft.options.where((o) => o.text.trim().isNotEmpty).toList();
    return Poll(
      id: id,
      targetType: draft.targetType,
      targetId: draft.targetId,
      creatorId: creatorId,
      question: draft.question.trim(),
      description: (draft.description == null || draft.description!.trim().isEmpty)
          ? null
          : draft.description!.trim(),
      mainImage: draft.mainImage,
      options: <PollOption>[
        for (var i = 0; i < cleaned.length; i++)
          PollOption(
            id: '${id}_o${i + 1}',
            text: cleaned[i].text.trim(),
            image: cleaned[i].image,
            voteCount: 0,
            votePercentage: 0,
          ),
      ],
      allowsMultiple: draft.allowsMultiple,
      closesAt: draft.closesAt,
      voteType: draft.voteType,
      pricePerVote: price,
      feePerVote: fee,
      totalPerVote: price == null ? null : Money(price.kobo + fee!.kobo),
      votesPerUser: draft.votesPerUser,
      totalVotes: 0,
      status: PollStatus.open,
      myVotedOptionIds: const <String>[],
      myVoteCount: 0,
      canEdit: true,
      createdAt: createdAt,
    );
  }

  @override
  Future<Poll> createPoll(PollDraft draft) async {
    await _wait();
    final me = await _meId();
    _validateDraft(draft);
    _counter++;
    final poll = _fromDraft(
      draft,
      id: 'p_new$_counter',
      creatorId: me,
      createdAt: _clock(),
    );
    await _replace(poll);
    return _view(poll, me);
  }

  @override
  Future<Poll> updatePoll(String pollId, PollDraft draft) async {
    await _wait();
    final me = await _meId();
    final existing = await _find(pollId);
    if (existing.creatorId != me) throw _invalid('Only the creator can edit this poll.');
    if (existing.totalVotes > 0) {
      throw _invalid('Polls that already have votes cannot be edited.');
    }
    _validateDraft(draft);
    final updated = _fromDraft(
      draft,
      id: existing.id,
      creatorId: existing.creatorId,
      createdAt: existing.createdAt,
    );
    await _replace(updated);
    return _view(updated, me);
  }

  @override
  Future<Poll> voteFree({required String pollId, required List<String> optionIds}) async {
    await _wait();
    final me = await _meId();
    final poll = await _find(pollId);
    _ensureVotable(poll);
    if (poll.voteType != VoteType.free) throw _invalid('This poll needs payment to vote.');
    _validateSelection(poll, optionIds);
    final updated = _applyVotes(poll, optionIds);
    await _replace(updated);
    return _view(updated, me);
  }

  VoteQuote _quote(Poll poll, List<String> optionIds) {
    final count = optionIds.length;
    return VoteQuote(
      pollId: poll.id,
      optionIds: optionIds,
      price: Money(poll.pricePerVote!.kobo * count),
      fee: Money(poll.feePerVote!.kobo * count),
      total: Money(poll.totalPerVote!.kobo * count),
    );
  }

  @override
  Future<VoteQuote> getVoteQuote({required String pollId, required List<String> optionIds}) async {
    await _wait();
    await _meId();
    final poll = await _find(pollId);
    _ensureVotable(poll);
    if (poll.voteType != VoteType.paid) throw _invalid('This poll is free to vote on.');
    _validateSelection(poll, optionIds);
    return _quote(poll, optionIds);
  }

  @override
  Future<VoteReceipt> confirmPaidVote({required String pollId, required List<String> optionIds}) async {
    await _wait();
    final me = await _meId();
    final poll = await _find(pollId);
    _ensureVotable(poll);
    if (poll.voteType != VoteType.paid) throw _invalid('This poll is free to vote on.');
    _validateSelection(poll, optionIds);
    final quote = _quote(poll, optionIds);

    if (!wallet.canAfford(quote.total)) {
      throw _invalid(
        'Your wallet balance is too low for this vote.',
        details: <String, dynamic>{'code': 'insufficient_balance'},
      );
    }

    wallet.debit(quote.total);
    _counter++;
    final now = _clock();
    final reference = 'MOCKVOTE-$_counter';
    final transactionId = 'tx_vote$_counter';
    wallet.record(
      Transaction(
        id: transactionId,
        type: TransactionType.votePayment,
        amount: quote.total,
        status: TransactionStatus.successful,
        reference: reference,
        createdAt: now,
        pollId: poll.id,
        description: 'Vote: ${poll.question}',
      ),
    );
    await _replace(_applyVotes(poll, optionIds));
    return VoteReceipt(
      id: 'r_$_counter',
      pollId: poll.id,
      optionIds: optionIds,
      price: quote.price,
      fee: quote.fee,
      total: quote.total,
      status: PaymentStatus.successful,
      reference: reference,
      createdAt: now,
      transactionId: transactionId,
    );
  }
}
