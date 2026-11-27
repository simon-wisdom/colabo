import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll_option.dart';

/// A poll in a group or space. All counts and money come from the server.
class Poll {
  const Poll({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.creatorId,
    required this.question,
    this.description,
    this.mainImage,
    required this.options,
    required this.allowsMultiple,
    required this.closesAt,
    required this.voteType,
    this.pricePerVote,
    this.feePerVote,
    this.totalPerVote,
    required this.votesPerUser,
    required this.totalVotes,
    required this.status,
    required this.myVotedOptionIds,
    required this.myVoteCount,
    required this.canEdit,
    required this.createdAt,
  });

  factory Poll.fromJson(Map<String, dynamic> json) {
    return Poll(
      id: json['id'] as String,
      targetType: PollTargetType.fromJson(json['target_type'] as String),
      targetId: json['target_id'] as String,
      creatorId: json['creator_id'] as String,
      question: json['question'] as String,
      description: json['description'] as String?,
      mainImage: json['main_image'] == null ? null : MediaFile.fromJson(json['main_image'] as Map<String, dynamic>),
      options: (json['options'] as List<dynamic>? ?? const <dynamic>[]).map((e) => PollOption.fromJson(e as Map<String, dynamic>)).toList(),
      allowsMultiple: json['allows_multiple'] as bool,
      closesAt: DateTime.parse(json['closes_at'] as String),
      voteType: VoteType.fromJson(json['vote_type'] as String),
      pricePerVote: json['price_per_vote'] == null ? null : Money.fromJson(json['price_per_vote'] as int),
      feePerVote: json['fee_per_vote'] == null ? null : Money.fromJson(json['fee_per_vote'] as int),
      totalPerVote: json['total_per_vote'] == null ? null : Money.fromJson(json['total_per_vote'] as int),
      votesPerUser: json['votes_per_user'] as int,
      totalVotes: json['total_votes'] as int,
      status: PollStatus.fromJson(json['status'] as String),
      myVotedOptionIds: (json['my_voted_option_ids'] as List<dynamic>? ?? const <dynamic>[]).cast<String>().toList(),
      myVoteCount: json['my_vote_count'] as int,
      canEdit: json['can_edit'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final PollTargetType targetType;
  final String targetId;
  final String creatorId;
  final String question;
  final String? description;
  final MediaFile? mainImage;
  final List<PollOption> options;
  final bool allowsMultiple;
  final DateTime closesAt;
  final VoteType voteType;
  final Money? pricePerVote;
  final Money? feePerVote;
  final Money? totalPerVote;
  final int votesPerUser;
  final int totalVotes;
  final PollStatus status;
  final List<String> myVotedOptionIds;
  final int myVoteCount;
  final bool canEdit;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'target_type': targetType.json,
      'target_id': targetId,
      'creator_id': creatorId,
      'question': question,
      'description': description,
      'main_image': mainImage?.toJson(),
      'options': options.map((e) => e.toJson()).toList(),
      'allows_multiple': allowsMultiple,
      'closes_at': closesAt.toIso8601String(),
      'vote_type': voteType.json,
      'price_per_vote': pricePerVote?.toJson(),
      'fee_per_vote': feePerVote?.toJson(),
      'total_per_vote': totalPerVote?.toJson(),
      'votes_per_user': votesPerUser,
      'total_votes': totalVotes,
      'status': status.json,
      'my_voted_option_ids': myVotedOptionIds,
      'my_vote_count': myVoteCount,
      'can_edit': canEdit,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Poll copyWith({
    String? id,
    PollTargetType? targetType,
    String? targetId,
    String? creatorId,
    String? question,
    String? description,
    MediaFile? mainImage,
    List<PollOption>? options,
    bool? allowsMultiple,
    DateTime? closesAt,
    VoteType? voteType,
    Money? pricePerVote,
    Money? feePerVote,
    Money? totalPerVote,
    int? votesPerUser,
    int? totalVotes,
    PollStatus? status,
    List<String>? myVotedOptionIds,
    int? myVoteCount,
    bool? canEdit,
    DateTime? createdAt,
  }) {
    return Poll(
      id: id ?? this.id,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      creatorId: creatorId ?? this.creatorId,
      question: question ?? this.question,
      description: description ?? this.description,
      mainImage: mainImage ?? this.mainImage,
      options: options ?? this.options,
      allowsMultiple: allowsMultiple ?? this.allowsMultiple,
      closesAt: closesAt ?? this.closesAt,
      voteType: voteType ?? this.voteType,
      pricePerVote: pricePerVote ?? this.pricePerVote,
      feePerVote: feePerVote ?? this.feePerVote,
      totalPerVote: totalPerVote ?? this.totalPerVote,
      votesPerUser: votesPerUser ?? this.votesPerUser,
      totalVotes: totalVotes ?? this.totalVotes,
      status: status ?? this.status,
      myVotedOptionIds: myVotedOptionIds ?? this.myVotedOptionIds,
      myVoteCount: myVoteCount ?? this.myVoteCount,
      canEdit: canEdit ?? this.canEdit,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
