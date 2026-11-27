import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/enums.dart';

/// Funding session and its status. Status is from the server only.
class FundingStatus {
  const FundingStatus({
    required this.reference,
    required this.status,
    required this.amount,
    this.checkoutUrl,
    this.updatedAt,
  });

  factory FundingStatus.fromJson(Map<String, dynamic> json) {
    return FundingStatus(
      reference: json['reference'] as String,
      status: PaymentStatus.fromJson(json['status'] as String),
      amount: Money.fromJson(json['amount'] as int),
      checkoutUrl: json['checkout_url'] as String?,
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String reference;
  final PaymentStatus status;
  final Money amount;
  final String? checkoutUrl;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'reference': reference,
      'status': status.json,
      'amount': amount.toJson(),
      'checkout_url': checkoutUrl,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  FundingStatus copyWith({
    String? reference,
    PaymentStatus? status,
    Money? amount,
    String? checkoutUrl,
    DateTime? updatedAt,
  }) {
    return FundingStatus(
      reference: reference ?? this.reference,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      checkoutUrl: checkoutUrl ?? this.checkoutUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
