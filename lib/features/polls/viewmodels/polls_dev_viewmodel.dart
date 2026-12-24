import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/core/result/async_state.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:flutter/foundation.dart';

/// TEMPORARY. Lists mock polls for one group and one space so the poll screens
/// can be tried before Groups and Spaces exist. Removed with the dev screen.
class PollsDevViewModel extends ChangeNotifier {
  PollsDevViewModel({required PollRepository pollRepository}) : _polls = pollRepository;

  static const String groupId = 'g1';
  static const String spaceId = 's1';

  final PollRepository _polls;

  AsyncState<List<Poll>> _groupPolls = const AsyncState<List<Poll>>.loading();
  AsyncState<List<Poll>> _spacePolls = const AsyncState<List<Poll>>.loading();

  AsyncState<List<Poll>> get groupPolls => _groupPolls;
  AsyncState<List<Poll>> get spacePolls => _spacePolls;

  Future<void> load() async {
    _groupPolls = await _fetch(PollTargetType.group, groupId);
    _spacePolls = await _fetch(PollTargetType.space, spaceId);
    notifyListeners();
  }

  Future<AsyncState<List<Poll>>> _fetch(PollTargetType type, String id) async {
    try {
      final page = await _polls.getPolls(targetType: type, targetId: id);
      return AsyncState.fromList<Poll>(page.items);
    } on ApiException catch (error) {
      return AsyncState<List<Poll>>.failure(error.userMessage);
    } on Object {
      return const AsyncState<List<Poll>>.failure('Something went wrong. Please try again.');
    }
  }
}
