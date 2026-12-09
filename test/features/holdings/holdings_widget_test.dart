import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tick_trade/features/holdings/data/holding.dart';
import 'package:tick_trade/features/holdings/data/holdings_repository.dart';
import 'package:tick_trade/features/holdings/domain/holdings_sorter.dart';
import 'package:tick_trade/features/holdings/presentation/holdings_screen.dart';
import 'package:tick_trade/features/holdings/providers/holdings_providers.dart';
import 'package:tick_trade/services/market_feed/market_feed.dart';
import 'package:tick_trade/services/market_feed/quote_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('default sort is P&L descending', (tester) async {
    final feed = MarketFeed(periodicTimer: (d, c) => _NoopTimer());
    // Inject LTPs so P&L order is deterministic: INFY gain, TCS loss.
    feed.debugInjectPrice('INFY', Decimal.parse('2000.00')); // prev 1850
    feed.debugInjectPrice('TCS', Decimal.parse('4000.00')); // prev 4100
    feed.flush();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          marketFeedProvider.overrideWithValue(feed),
          holdingsRepositoryProvider.overrideWithValue(
            _MemHoldings([
              Holding(
                symbol: 'TCS',
                quantity: 1,
                avgCost: Decimal.parse('4100.00'),
              ),
              Holding(
                symbol: 'INFY',
                quantity: 1,
                avgCost: Decimal.parse('1850.00'),
              ),
            ]),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: HoldingsScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('P&L'), findsWidgets);

    // INFY (gain) should appear before TCS (loss) with default P&L desc.
    final infy = tester.getTopLeft(find.text('INFY'));
    final tcs = tester.getTopLeft(find.text('TCS'));
    expect(infy.dy < tcs.dy, isTrue);

    // Confirm sort field default.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HoldingsScreen)),
    );
    expect(
      container.read(holdingsSortFieldProvider),
      HoldingsSortField.pnl,
    );
    expect(container.read(holdingsSortAscendingProvider), isFalse);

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

class _MemHoldings implements HoldingsRepository {
  _MemHoldings(this.items);
  List<Holding> items;

  @override
  Future<List<Holding>> load() async => items;

  @override
  Future<void> save(List<Holding> holdings) async => items = holdings;
}
