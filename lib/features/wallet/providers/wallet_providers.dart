import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../data/shared_prefs_wallet_repository.dart';
import '../data/wallet_repository.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return SharedPrefsWalletRepository();
});

/// Async wallet balance; reload after successful orders.
final walletBalanceProvider =
    StateNotifierProvider<WalletBalanceNotifier, AsyncValue<Decimal>>((ref) {
      return WalletBalanceNotifier(ref.watch(walletRepositoryProvider));
    });

class WalletBalanceNotifier extends StateNotifier<AsyncValue<Decimal>> {
  WalletBalanceNotifier(this._repo) : super(const AsyncValue.loading()) {
    reload();
  }

  final WalletRepository _repo;

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_repo.loadBalance);
  }

  Future<void> setBalance(Decimal balance) async {
    await _repo.saveBalance(balance);
    state = AsyncValue.data(balance);
  }

  Decimal get valueOrStarting =>
      state.valueOrNull ?? kStartingWalletBalance;
}
