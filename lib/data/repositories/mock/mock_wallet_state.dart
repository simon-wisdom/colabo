import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/transaction.dart';

/// The mock wallet that stands in for the server. It is shared by the mock
/// repositories (paid votes now, the wallet screens later), so a payment made
/// in one place shows up in the other. Mock mode only.
class MockWalletState {
  MockWalletState({Money? balance}) : _balance = balance ?? const Money(500000);

  Money _balance;
  final List<Transaction> _transactions = <Transaction>[];

  Money get balance => _balance;

  List<Transaction> get transactions => List<Transaction>.unmodifiable(_transactions);

  bool canAfford(Money amount) => _balance.kobo >= amount.kobo;

  void debit(Money amount) {
    _balance = Money(_balance.kobo - amount.kobo);
  }

  void record(Transaction transaction) {
    _transactions.insert(0, transaction);
  }
}
