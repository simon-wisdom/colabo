import 'package:collabo/core/models/money.dart';

/// Server summary shown before a paid poll is published.
class PollPublishPreview {
  const PollPublishPreview({
    required this.pricePerVote,
    required this.feePerVote,
    this.estimatedProceedsPerVote,
  });

  factory PollPublishPreview.fromJson(Map<String, dynamic> json) {
    return PollPublishPreview(
      pricePerVote: Money.fromJson(json['price_per_vote'] as int),
      feePerVote: Money.fromJson(json['fee_per_vote'] as int),
      estimatedProceedsPerVote: json['estimated_proceeds_per_vote'] == null ? null : Money.fromJson(json['estimated_proceeds_per_vote'] as int),
    );
  }

  final Money pricePerVote;
  final Money feePerVote;
  final Money? estimatedProceedsPerVote;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'price_per_vote': pricePerVote.toJson(),
      'fee_per_vote': feePerVote.toJson(),
      'estimated_proceeds_per_vote': estimatedProceedsPerVote?.toJson(),
    };
  }

  PollPublishPreview copyWith({
    Money? pricePerVote,
    Money? feePerVote,
    Money? estimatedProceedsPerVote,
  }) {
    return PollPublishPreview(
      pricePerVote: pricePerVote ?? this.pricePerVote,
      feePerVote: feePerVote ?? this.feePerVote,
      estimatedProceedsPerVote: estimatedProceedsPerVote ?? this.estimatedProceedsPerVote,
    );
  }
}
