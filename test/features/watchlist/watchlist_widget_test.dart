import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tick_trade/features/watchlist/data/watchlist.dart';
import 'package:tick_trade/features/watchlist/data/watchlist_repository.dart';
import 'package:tick_trade/features/watchlist/domain/watchlist_validator.dart';
import 'package:tick_trade/features/watchlist/presentation/watchlist_screen.dart';
import 'package:tick_trade/features/watchlist/providers/watchlist_providers.dart';
import 'package:tick_trade/services/market_feed/market_feed.dart';
import 'package:tick_trade/services/market_feed/quote_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('empty watchlist shows empty state with Add stocks', (
    tester,
  ) async {
    final feed = MarketFeed(periodicTimer: (d, c) => _NoopTimer());
    final notifier = _SeededWatchlists([
      const Watchlist(id: 'w1', name: 'My Watchlist', symbols: []),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          marketFeedProvider.overrideWithValue(feed),
          watchlistsProvider.overrideWith((ref) => notifier),
        ],
        child: const MaterialApp(home: Scaffold(body: WatchlistScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('This watchlist is empty'), findsOneWidget);
    // Actions row + empty-state CTA both expose "Add stocks".
    expect(find.text('Add stocks'), findsAtLeastNWidgets(1));
    feed.dispose();
  });

  testWidgets('reorder keeps ValueKey symbol binding', (tester) async {
    final feed = MarketFeed(periodicTimer: (d, c) => _NoopTimer());
    final notifier = _SeededWatchlists([
      const Watchlist(id: 'w1', name: 'My Watchlist', symbols: ['TCS', 'INFY']),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          marketFeedProvider.overrideWithValue(feed),
          watchlistsProvider.overrideWith((ref) => notifier),
        ],
        child: const MaterialApp(home: Scaffold(body: WatchlistScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('TCS')), findsOneWidget);
    expect(find.byKey(const ValueKey('INFY')), findsOneWidget);

    await notifier.reorder('w1', 0, 1);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('TCS')), findsOneWidget);
    expect(find.byKey(const ValueKey('INFY')), findsOneWidget);
    expect(notifier.state.value![0].symbols, ['INFY', 'TCS']);
    feed.dispose();
  });
}

class _NoopTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => false;

  @override
  int get tick => 0;
}

class _SeededWatchlists extends WatchlistsNotifier {
  _SeededWatchlists(List<Watchlist> seed)
    : super(_MemoryRepo(seed), const WatchlistValidator()) {
    state = AsyncValue.data(seed);
  }
}

class _MemoryRepo implements WatchlistRepository {
  _MemoryRepo(this._lists);
  List<Watchlist> _lists;

  @override
  Future<List<Watchlist>> load() async => _lists;

  @override
  Future<void> save(List<Watchlist> watchlists) async {
    _lists = watchlists;
  }
}
