import 'package:decimal/decimal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/decimal_utils.dart';
import 'wallet_repository.dart';

const _kWalletKey = 'ticktrade.wallet';

/// SharedPreferences wallet store; falls back to the starting balance.
class SharedPrefsWalletRepository implements WalletRepository {
  SharedPrefsWalletRepository({SharedPreferences? prefs})
    : _prefsFuture = prefs != null
          ? Future.value(prefs)
          : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  @override
  Future<Decimal> loadBalance() async {
    try {
      final prefs = await _prefsFuture;
      final raw = prefs.getString(_kWalletKey);
      final parsed = tryParseDecimal(raw);
      if (parsed == null) return kStartingWalletBalance;
      return roundHalfUp(parsed);
    } on Object {
      return kStartingWalletBalance;
    }
  }

  @override
  Future<void> saveBalance(Decimal balance) async {
    try {
      final prefs = await _prefsFuture;
      await prefs.setString(
        _kWalletKey,
        decimalToStorage(roundHalfUp(balance)),
      );
    } on Object catch (e) {
      throw StorageFailure('Failed to save wallet: $e');
    }
  }
}
