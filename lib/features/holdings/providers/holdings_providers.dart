import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/holding.dart';
import '../data/holdings_repository.dart';
import '../data/shared_prefs_holdings_repository.dart';
import '../domain/holdings_sorter.dart';

final holdingsRepositoryProvider = Provider<HoldingsRepository>((ref) {
  return SharedPrefsHoldingsRepository();
});

final holdingsProvider =
    StateNotifierProvider<HoldingsNotifier, AsyncValue<List<Holding>>>((ref) {
      return HoldingsNotifier(ref.watch(holdingsRepositoryProvider));
    });

class HoldingsNotifier extends StateNotifier<AsyncValue<List<Holding>>> {
  HoldingsNotifier(this._repo) : super(const AsyncValue.loading()) {
    reload();
  }

  final HoldingsRepository _repo;

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_repo.load);
  }

  Future<void> replaceAll(List<Holding> holdings) async {
    await _repo.save(holdings);
    state = AsyncValue.data(holdings);
  }

  int quantityFor(String symbol) {
    final list = state.valueOrNull ?? const [];
    for (final h in list) {
      if (h.symbol == symbol) return h.quantity;
    }
    return 0;
  }
}

final holdingsSortFieldProvider = StateProvider<HoldingsSortField>(
  (ref) => HoldingsSortField.pnl,
);

final holdingsSortAscendingProvider = StateProvider<bool>((ref) => false);
