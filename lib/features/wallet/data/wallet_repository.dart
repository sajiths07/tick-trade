import 'package:decimal/decimal.dart';

/// Persistence contract for the simulated trading wallet.
abstract class WalletRepository {
  Future<Decimal> loadBalance();
  Future<void> saveBalance(Decimal balance);
}
