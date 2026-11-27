import 'package:collabo/core/models/money.dart';

/// Balance as reported by the server. Never edited locally.
class WalletBalance {
  const WalletBalance({
    required this.available,
    required this.updatedAt,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    return WalletBalance(
      available: Money.fromJson(json['available'] as int),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final Money available;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'available': available.toJson(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  WalletBalance copyWith({
    Money? available,
    DateTime? updatedAt,
  }) {
    return WalletBalance(
      available: available ?? this.available,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
