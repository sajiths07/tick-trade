import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/stocks.dart';
import '../../../services/market_feed/quote_providers.dart';
import '../../../shared/models/quote_sort.dart';
import '../domain/market_sorter.dart';

const _sorter = MarketSorter();

final marketSortFieldProvider = StateProvider<QuoteSortField>(
  (ref) => QuoteSortField.symbol,
);

final marketSortAscendingProvider = StateProvider<bool>((ref) => true);

/// Sorted market symbols; throttled so live ticks do not thrash row order.
final marketSortedSymbolsProvider = Provider<List<String>>((ref) {
  final field = ref.watch(marketSortFieldProvider);
  final ascending = ref.watch(marketSortAscendingProvider);
  ref.watch(_marketSortThrottleTickProvider);

  final quotes = ref.read(quotesMapProvider);
  final list = [
    for (final symbol in kSeedSymbols)
      if (quotes[symbol] != null) quotes[symbol]!,
  ];
  // Fall back to seed order while quotes warm up.
  if (list.isEmpty) return kSeedSymbols;

  final sorted = _sorter.sort(list, field: field, ascending: ascending);
  return sorted.map((q) => q.symbol).toList(growable: false);
});

final _marketSortThrottleTickProvider = Provider<int>((ref) {
  var tick = 0;
  Timer? timer;
  var pending = false;

  ref.listen(feedBatchProvider, (prev, next) {
    pending = true;
    timer ??= Timer(const Duration(milliseconds: 350), () {
      timer = null;
      if (pending) {
        pending = false;
        tick++;
        ref.invalidateSelf();
      }
    });
  });

  ref.onDispose(() => timer?.cancel());
  return tick;
});

/// Toggles sort field; tapping the active field flips direction.
void toggleMarketSort(WidgetRef ref, QuoteSortField field) {
  final current = ref.read(marketSortFieldProvider);
  if (current == field) {
    ref.read(marketSortAscendingProvider.notifier).state =
        !ref.read(marketSortAscendingProvider);
  } else {
    ref.read(marketSortFieldProvider.notifier).state = field;
    ref.read(marketSortAscendingProvider.notifier).state =
        field == QuoteSortField.symbol;
  }
}
