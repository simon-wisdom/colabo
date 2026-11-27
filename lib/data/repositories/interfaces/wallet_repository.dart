import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/bank.dart';
import 'package:collabo/data/models/bank_account.dart';
import 'package:collabo/data/models/funding_status.dart';
import 'package:collabo/data/models/paged.dart';
import 'package:collabo/data/models/transaction.dart';
import 'package:collabo/data/models/wallet_balance.dart';

/// Balance, fund, withdraw and history only. The client never changes the balance; it refetches.
///
/// Implementations throw ApiException (section B) on failure.
abstract class WalletRepository {
  /// Balance from the server.
  Future<WalletBalance> getBalance();

  /// Transaction history.
  Future<Paged<Transaction>> getTransactions({String? cursor});

  /// One transaction.
  Future<Transaction> getTransaction(String transactionId);

  /// Starts funding. Returns a reference and a checkout url.
  Future<FundingStatus> initiateFunding({required Money amount});

  /// Funding status after checkout. Pending, successful or failed come from the server only.
  Future<FundingStatus> getFundingStatus(String reference);

  /// Banks for withdrawal.
  Future<List<Bank>> getBanks();

  /// Name enquiry for a bank account.
  Future<BankAccount> resolveAccount({required String bankCode, required String accountNumber});

  /// Requests a withdrawal. Stays pending until the server confirms.
  Future<Transaction> withdraw({required Money amount, required BankAccount account});
}
