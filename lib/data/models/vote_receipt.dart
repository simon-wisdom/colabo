import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/enums.dart';

/// Receipt after the server confirms a paid vote.
class VoteReceipt {
  const VoteReceipt({
    required this.id,
    required this.pollId,
    required this.optionIds,
    required this.price,
    required this.fee,
    required this.total,
    required this.status,
    required this.reference,
    required this.createdAt,
    this.transactionId,
  });

  factory VoteReceipt.fromJson(Map<String, dynamic> json) {
    return VoteReceipt(
      id: json['id'] as String,
      pollId: json['poll_id'] as String,
      optionIds: (json['option_ids'] as List<dynamic>? ?? const <dynamic>[]).cast<String>().toList(),
      price: Money.fromJson(json['price'] as int),
      fee: Money.fromJson(json['fee'] as int),
      total: Money.fromJson(json['total'] as int),
      status: PaymentStatus.fromJson(json['status'] as String),
      reference: json['reference'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      transactionId: json['transaction_id'] as String?,
    );
  }

  final String id;
  final String pollId;
  final List<String> optionIds;
  final Money price;
  final Money fee;
  final Money total;
  final PaymentStatus status;
  final String reference;
  final DateTime createdAt;
  final String? transactionId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'poll_id': pollId,
      'option_ids': optionIds,
      'price': price.toJson(),
      'fee': fee.toJson(),
      'total': total.toJson(),
      'status': status.json,
      'reference': reference,
      'created_at': createdAt.toIso8601String(),
      'transaction_id': transactionId,
    };
  }

  VoteReceipt copyWith({
    String? id,
    String? pollId,
    List<String>? optionIds,
    Money? price,
    Money? fee,
    Money? total,
    PaymentStatus? status,
    String? reference,
    DateTime? createdAt,
    String? transactionId,
  }) {
    return VoteReceipt(
      id: id ?? this.id,
      pollId: pollId ?? this.pollId,
      optionIds: optionIds ?? this.optionIds,
      price: price ?? this.price,
      fee: fee ?? this.fee,
      total: total ?? this.total,
      status: status ?? this.status,
      reference: reference ?? this.reference,
      createdAt: createdAt ?? this.createdAt,
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
