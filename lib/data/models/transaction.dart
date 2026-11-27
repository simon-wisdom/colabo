import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/bank_account.dart';
import 'package:collabo/data/models/enums.dart';

/// A wallet transaction.
class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.status,
    required this.reference,
    required this.createdAt,
    this.bankAccount,
    this.pollId,
    this.description,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: TransactionType.fromJson(json['type'] as String),
      amount: Money.fromJson(json['amount'] as int),
      status: TransactionStatus.fromJson(json['status'] as String),
      reference: json['reference'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      bankAccount: json['bank_account'] == null ? null : BankAccount.fromJson(json['bank_account'] as Map<String, dynamic>),
      pollId: json['poll_id'] as String?,
      description: json['description'] as String?,
    );
  }

  final String id;
  final TransactionType type;
  final Money amount;
  final TransactionStatus status;
  final String reference;
  final DateTime createdAt;
  final BankAccount? bankAccount;
  final String? pollId;
  final String? description;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.json,
      'amount': amount.toJson(),
      'status': status.json,
      'reference': reference,
      'created_at': createdAt.toIso8601String(),
      'bank_account': bankAccount?.toJson(),
      'poll_id': pollId,
      'description': description,
    };
  }

  Transaction copyWith({
    String? id,
    TransactionType? type,
    Money? amount,
    TransactionStatus? status,
    String? reference,
    DateTime? createdAt,
    BankAccount? bankAccount,
    String? pollId,
    String? description,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      reference: reference ?? this.reference,
      createdAt: createdAt ?? this.createdAt,
      bankAccount: bankAccount ?? this.bankAccount,
      pollId: pollId ?? this.pollId,
      description: description ?? this.description,
    );
  }
}
