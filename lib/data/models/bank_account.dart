/// A resolved bank account. accountName comes from name enquiry.
class BankAccount {
  const BankAccount({
    required this.bankCode,
    required this.bankName,
    required this.accountNumber,
    this.accountName,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      bankCode: json['bank_code'] as String,
      bankName: json['bank_name'] as String,
      accountNumber: json['account_number'] as String,
      accountName: json['account_name'] as String?,
    );
  }

  final String bankCode;
  final String bankName;
  final String accountNumber;
  final String? accountName;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bank_code': bankCode,
      'bank_name': bankName,
      'account_number': accountNumber,
      'account_name': accountName,
    };
  }

  BankAccount copyWith({
    String? bankCode,
    String? bankName,
    String? accountNumber,
    String? accountName,
  }) {
    return BankAccount(
      bankCode: bankCode ?? this.bankCode,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountName: accountName ?? this.accountName,
    );
  }
}
