import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/core/result/async_state.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:flutter/foundation.dart';

/// One poll: its results, the answers the user picked and free voting. Paid
/// voting continues on the Paid vote confirmation screen.
class PollDetailViewModel extends ChangeNotifier {
  PollDetailViewModel({
    required this.pollId,
    required PollRepository pollRepository,
  }) : _polls = pollRepository;

  final String pollId;
  final PollRepository _polls;

  AsyncState<Poll> _state = const AsyncState<Poll>.loading();
  final Set<String> _selected = <String>{};
  bool _isVoting = false;
  String? _errorMessage;

  AsyncState<Poll> get state => _state;
  Poll? get poll => _state.dataOrNull;
  Set<String> get selectedOptionIds => Set<String>.unmodifiable(_selected);
  bool get isVoting => _isVoting;
  String? get errorMessage => _errorMessage;

  bool get isOpen => poll?.status == PollStatus.open;
  bool get isPaid => poll?.voteType == VoteType.paid;

  /// How many more votes this person may cast (from the server's numbers).
  int get remainingVotes {
    final current = poll;
    if (current == null) return 0;
    final left = current.votesPerUser - current.myVoteCount;
    return left < 0 ? 0 : left;
  }

  bool get canVote => isOpen && remainingVotes > 0;
  bool get canSubmit => canVote && _selected.isNotEmpty && !_isVoting;

  /// Loads the poll. With [silent] the current content stays visible.
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _state = const AsyncState<Poll>.loading();
      notifyListeners();
    }
    try {
      final loaded = await _polls.getPoll(pollId);
      _selected.removeWhere((id) => !loaded.options.any((o) => o.id == id));
      _state = AsyncState<Poll>.data(loaded);
    } on ApiException catch (error) {
      if (!silent || poll == null) _state = AsyncState<Poll>.failure(error.userMessage);
    } on Object {
      if (!silent || poll == null) {
        _state = const AsyncState<Poll>.failure('Something went wrong. Please try again.');
      }
    }
    notifyListeners();
  }

  /// Single-answer polls keep one answer. Multiple-answer polls toggle, up to
  /// the votes this person has left.
  void toggleOption(String optionId) {
    final current = poll;
    if (current == null || !canVote) return;
    _errorMessage = null;
    if (!current.allowsMultiple) {
      _selected
        ..clear()
        ..add(optionId);
    } else if (_selected.contains(optionId)) {
      _selected.remove(optionId);
    } else if (_selected.length < remainingVotes) {
      _selected.add(optionId);
    }
    notifyListeners();
  }

  /// Votes on a free poll. Returns true when the server accepted it.
  Future<bool> voteFree() async {
    if (!canSubmit || isPaid) return false;
    _isVoting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _polls.voteFree(pollId: pollId, optionIds: _selected.toList());
      _selected.clear();
      _state = AsyncState<Poll>.data(updated);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.userMessage;
      return false;
    } on Object {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isVoting = false;
      notifyListeners();
    }
  }
}
