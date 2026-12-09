import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/market_feed/quote_providers.dart';
import '../domain/holdings_sorter.dart';
import '../domain/pnl_calculator.dart';
import 'holdings_providers.dart';

const _pnlCalc = PnlCalculator();
const _sorter = HoldingsSorter();

/// Row snapshots from the current holdings + quote map (same prices as summary).
final holdingsRowsProvider = Provider<List<HoldingPnl>>((ref) {
  final holdings = ref.watch(holdingsProvider).valueOrNull ?? const [];
  final quotes = ref.watch(quotesMapProvider);
  final ltps = <String, Decimal>{
    for (final e in quotes.entries) e.key: e.value.ltp,
  };
  return _pnlCalc.rows(holdings, ltps);
});

final holdingsSummaryProvider = Provider<PortfolioSummary>((ref) {
  final rows = ref.watch(holdingsRowsProvider);
  return _pnlCalc.summaryFromRows(rows);
});

/// Sorted symbol order; re-evaluated on holdings/sort changes and throttled ticks.
final holdingsSortedSymbolsProvider = Provider<List<String>>((ref) {
  final field = ref.watch(holdingsSortFieldProvider);
  final ascending = ref.watch(holdingsSortAscendingProvider);
  ref.watch(holdingsProvider);
  ref.watch(_sortThrottleTickProvider);

  final rows = ref.read(holdingsRowsProvider);
  final sorted = _sorter.sort(rows, field: field, ascending: ascending);
  // List == is deep; Riverpod skips notify when the symbol order is unchanged.
  return sorted.map((r) => r.symbol).toList(growable: false);
});

/// Bumps at most every 350ms when prices flush, to avoid reorder thrash.
final _sortThrottleTickProvider = Provider<int>((ref) {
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
