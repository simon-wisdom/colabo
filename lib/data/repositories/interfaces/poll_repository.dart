import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/paged.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/models/poll_draft.dart';
import 'package:collabo/data/models/poll_publish_preview.dart';
import 'package:collabo/data/models/vote_quote.dart';
import 'package:collabo/data/models/vote_receipt.dart';

/// Polls for groups and spaces. Fees, totals and counts always come from the server.
///
/// Implementations throw ApiException (section B) on failure.
abstract class PollRepository {
  /// One poll.
  Future<Poll> getPoll(String pollId);

  /// Polls for a group or space.
  Future<Paged<Poll>> getPolls({required PollTargetType targetType, required String targetId, String? cursor});

  /// Server summary shown before a paid poll is published.
  Future<PollPublishPreview> getPublishPreview({required Money pricePerVote});

  /// Creates a poll. Images must already be uploaded.
  Future<Poll> createPoll(PollDraft draft);

  /// Edits a poll (author).
  Future<Poll> updatePoll(String pollId, PollDraft draft);

  /// Votes on a free poll.
  Future<Poll> voteFree({required String pollId, required List<String> optionIds});

  /// Server quote (price, fee, total) shown before paying.
  Future<VoteQuote> getVoteQuote({required String pollId, required List<String> optionIds});

  /// Pays and votes from the wallet. Succeeds only when the server confirms payment.
  Future<VoteReceipt> confirmPaidVote({required String pollId, required List<String> optionIds});
}
