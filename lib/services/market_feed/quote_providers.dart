import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/quote.dart';
import 'feed_config.dart';
import 'market_feed.dart';

/// App-lifetime mock feed. Started eagerly with the provider container.
final marketFeedProvider = Provider<MarketFeed>((ref) {
  final feed = MarketFeed();
  feed.start();
  ref.onDispose(feed.dispose);
  return feed;
});

/// Snapshot of all quotes, updated only on batched flushes.
final quotesMapProvider =
    StateNotifierProvider<QuotesMapNotifier, Map<String, Quote>>((ref) {
      final feed = ref.watch(marketFeedProvider);
      final notifier = QuotesMapNotifier(Map<String, Quote>.from(feed.quotes));
      final sub = feed.updates.listen((changed) {
        notifier.applyFlush(feed, changed);
      });
      ref.onDispose(sub.cancel);
      return notifier;
    });

/// Holds the latest quote map and replaces entries only for flushed symbols.
class QuotesMapNotifier extends StateNotifier<Map<String, Quote>> {
  QuotesMapNotifier(super.state);

  void applyFlush(MarketFeed feed, Set<String> changed) {
    if (changed.isEmpty) return;
    final next = Map<String, Quote>.from(state);
    for (final symbol in changed) {
      final quote = feed.quoteFor(symbol);
      if (quote != null) next[symbol] = quote;
    }
    state = next;
  }
}

/// Per-symbol quote. Widgets should `select` fields to minimise rebuilds.
final quoteProvider = Provider.family<Quote?, String>((ref, symbol) {
  return ref.watch(quotesMapProvider.select((map) => map[symbol]));
});

/// Current ticks/sec per stock setting (updated by debug UI).
final tickRateProvider = StateProvider<double>(
  (ref) => defaultTicksPerSecondPerStock,
);

/// Measured aggregate ticks/sec for the debug sheet.
final measuredTicksPerSecProvider = StreamProvider<int>((ref) async* {
  final feed = ref.watch(marketFeedProvider);
  yield feed.measuredTicksPerSec;
  yield* Stream.periodic(
    const Duration(seconds: 1),
    (_) => feed.measuredTicksPerSec,
  );
});

/// Keeps [tickRateProvider] applied to the live feed.
final tickRateBinderProvider = Provider<void>((ref) {
  final feed = ref.watch(marketFeedProvider);
  final rate = ref.watch(tickRateProvider);
  feed.setTicksPerSecondPerStock(rate);
});

/// Emits whenever any symbol flushes — used by holdings sort derivation.
final feedBatchProvider = StreamProvider<Set<String>>((ref) {
  final feed = ref.watch(marketFeedProvider);
  return feed.updates;
});
