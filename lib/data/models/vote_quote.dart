import 'package:collabo/core/models/money.dart';

/// Server quote shown on Paid vote confirmation, before payment.
class VoteQuote {
  const VoteQuote({
    required this.pollId,
    required this.optionIds,
    required this.price,
    required this.fee,
    required this.total,
    this.expiresAt,
  });

  factory VoteQuote.fromJson(Map<String, dynamic> json) {
    return VoteQuote(
      pollId: json['poll_id'] as String,
      optionIds: (json['option_ids'] as List<dynamic>? ?? const <dynamic>[]).cast<String>().toList(),
      price: Money.fromJson(json['price'] as int),
      fee: Money.fromJson(json['fee'] as int),
      total: Money.fromJson(json['total'] as int),
      expiresAt: json['expires_at'] == null ? null : DateTime.parse(json['expires_at'] as String),
    );
  }

  final String pollId;
  final List<String> optionIds;
  final Money price;
  final Money fee;
  final Money total;
  final DateTime? expiresAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'poll_id': pollId,
      'option_ids': optionIds,
      'price': price.toJson(),
      'fee': fee.toJson(),
      'total': total.toJson(),
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  VoteQuote copyWith({
    String? pollId,
    List<String>? optionIds,
    Money? price,
    Money? fee,
    Money? total,
    DateTime? expiresAt,
  }) {
    return VoteQuote(
      pollId: pollId ?? this.pollId,
      optionIds: optionIds ?? this.optionIds,
      price: price ?? this.price,
      fee: fee ?? this.fee,
      total: total ?? this.total,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
