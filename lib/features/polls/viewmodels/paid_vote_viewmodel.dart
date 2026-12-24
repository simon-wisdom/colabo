import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/models/poll_option.dart';
import 'package:collabo/data/models/vote_quote.dart';
import 'package:collabo/data/models/vote_receipt.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:flutter/foundation.dart';

enum PaidVoteStage { loadingQuote, ready, paying, success, failed }

/// The paid vote confirmation. A vote only counts, and success is only shown,
/// after the server confirms the payment and returns a receipt.
class PaidVoteViewModel extends ChangeNotifier {
  PaidVoteViewModel({
    required this.pollId,
    required this.optionIds,
    required PollRepository pollRepository,
  }) : _polls = pollRepository;

  final String pollId;
  final List<String> optionIds;
  final PollRepository _polls;

  PaidVoteStage _stage = PaidVoteStage.loadingQuote;
  Poll? _poll;
  VoteQuote? _quote;
  VoteReceipt? _receipt;
  String? _errorMessage;
  bool _insufficientBalance = false;

  PaidVoteStage get stage => _stage;
  Poll? get poll => _poll;
  VoteQuote? get quote => _quote;
  VoteReceipt? get receipt => _receipt;
  String? get errorMessage => _errorMessage;

  /// True when the server said the wallet balance is too low.
  bool get insufficientBalance => _insufficientBalance;

  List<PollOption> get selectedOptions {
    final current = _poll;
    if (current == null) return const <PollOption>[];
    return current.options.where((o) => optionIds.contains(o.id)).toList();
  }

  /// Asks the server for the price, fee and total.
  Future<void> load() async {
    _stage = PaidVoteStage.loadingQuote;
    _errorMessage = null;
    notifyListeners();
    try {
      _poll = await _polls.getPoll(pollId);
      _quote = await _polls.getVoteQuote(pollId: pollId, optionIds: optionIds);
      _stage = PaidVoteStage.ready;
    } on ApiException catch (error) {
      _errorMessage = error.userMessage;
      _stage = PaidVoteStage.failed;
    } on Object {
      _errorMessage = 'Something went wrong. Please try again.';
      _stage = PaidVoteStage.failed;
    }
    notifyListeners();
  }

  /// Pays from the wallet and votes. Success is shown only after the receipt.
  Future<void> confirm() async {
    if (_stage != PaidVoteStage.ready) return;
    _stage = PaidVoteStage.paying;
    _errorMessage = null;
    _insufficientBalance = false;
    notifyListeners();
    try {
      _receipt = await _polls.confirmPaidVote(pollId: pollId, optionIds: optionIds);
      _stage = PaidVoteStage.success;
    } on ApiException catch (error) {
      _errorMessage = error.userMessage;
      _insufficientBalance = error.details?['code'] == 'insufficient_balance';
      _stage = PaidVoteStage.ready;
    } on Object {
      _errorMessage = 'Something went wrong. Please try again.';
      _stage = PaidVoteStage.ready;
    }
    notifyListeners();
  }
}
