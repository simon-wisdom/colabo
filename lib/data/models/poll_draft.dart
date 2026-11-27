import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll_option_draft.dart';

/// What the creator submits for a poll. Price is entered by the creator; the server returns the fee.
class PollDraft {
  const PollDraft({
    required this.targetType,
    required this.targetId,
    required this.question,
    this.description,
    this.mainImage,
    required this.options,
    required this.allowsMultiple,
    required this.closesAt,
    required this.voteType,
    this.pricePerVote,
    required this.votesPerUser,
  });

  factory PollDraft.fromJson(Map<String, dynamic> json) {
    return PollDraft(
      targetType: PollTargetType.fromJson(json['target_type'] as String),
      targetId: json['target_id'] as String,
      question: json['question'] as String,
      description: json['description'] as String?,
      mainImage: json['main_image'] == null ? null : MediaFile.fromJson(json['main_image'] as Map<String, dynamic>),
      options: (json['options'] as List<dynamic>? ?? const <dynamic>[]).map((e) => PollOptionDraft.fromJson(e as Map<String, dynamic>)).toList(),
      allowsMultiple: json['allows_multiple'] as bool,
      closesAt: DateTime.parse(json['closes_at'] as String),
      voteType: VoteType.fromJson(json['vote_type'] as String),
      pricePerVote: json['price_per_vote'] == null ? null : Money.fromJson(json['price_per_vote'] as int),
      votesPerUser: json['votes_per_user'] as int,
    );
  }

  final PollTargetType targetType;
  final String targetId;
  final String question;
  final String? description;
  final MediaFile? mainImage;
  final List<PollOptionDraft> options;
  final bool allowsMultiple;
  final DateTime closesAt;
  final VoteType voteType;
  final Money? pricePerVote;
  final int votesPerUser;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'target_type': targetType.json,
      'target_id': targetId,
      'question': question,
      'description': description,
      'main_image': mainImage?.toJson(),
      'options': options.map((e) => e.toJson()).toList(),
      'allows_multiple': allowsMultiple,
      'closes_at': closesAt.toIso8601String(),
      'vote_type': voteType.json,
      'price_per_vote': pricePerVote?.toJson(),
      'votes_per_user': votesPerUser,
    };
  }

  PollDraft copyWith({
    PollTargetType? targetType,
    String? targetId,
    String? question,
    String? description,
    MediaFile? mainImage,
    List<PollOptionDraft>? options,
    bool? allowsMultiple,
    DateTime? closesAt,
    VoteType? voteType,
    Money? pricePerVote,
    int? votesPerUser,
  }) {
    return PollDraft(
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      question: question ?? this.question,
      description: description ?? this.description,
      mainImage: mainImage ?? this.mainImage,
      options: options ?? this.options,
      allowsMultiple: allowsMultiple ?? this.allowsMultiple,
      closesAt: closesAt ?? this.closesAt,
      voteType: voteType ?? this.voteType,
      pricePerVote: pricePerVote ?? this.pricePerVote,
      votesPerUser: votesPerUser ?? this.votesPerUser,
    );
  }
}
