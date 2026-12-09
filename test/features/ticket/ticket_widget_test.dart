import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tick_trade/features/holdings/data/holding.dart';
import 'package:tick_trade/features/holdings/data/holdings_repository.dart';
import 'package:tick_trade/features/holdings/providers/holdings_providers.dart';
import 'package:tick_trade/features/ticket/presentation/ticket_screen.dart';
import 'package:tick_trade/features/wallet/data/wallet_repository.dart';
import 'package:tick_trade/features/wallet/providers/wallet_providers.dart';
import 'package:tick_trade/services/market_feed/market_feed.dart';
import 'package:tick_trade/services/market_feed/quote_providers.dart';
import 'package:tick_trade/shared/models/enums.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows inline error for over-balance buy', (tester) async {
    final feed = MarketFeed(periodicTimer: (d, c) => _NoopTimer());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          marketFeedProvider.overrideWithValue(feed),
          walletRepositoryProvider.overrideWithValue(
            _MemWallet(Decimal.parse('100')),
          ),
          holdingsRepositoryProvider.overrideWithValue(_MemHoldings([])),
        ],
        child: const MaterialApp(
          home: TicketScreen(symbol: 'TCS'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '10');
    await tester.pumpAndSettle();

    expect(find.textContaining('Insufficient balance'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    feed.dispose();
  });

  testWidgets('shows inline error for oversell', (tester) async {
    final feed = MarketFeed(periodicTimer: (d, c) => _NoopTimer());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          marketFeedProvider.overrideWithValue(feed),
          walletRepositoryProvider.overrideWithValue(
            _MemWallet(Decimal.parse('100000')),
          ),
          holdingsRepositoryProvider.overrideWithValue(
            _MemHoldings([
              Holding(
                symbol: 'TCS',
                quantity: 2,
                avgCost: Decimal.parse('100'),
              ),
            ]),
          ),
        ],
        child: const MaterialApp(
          home: TicketScreen(
            symbol: 'TCS',
            initialSide: OrderSide.sell,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '5');
    await tester.pumpAndSettle();

    expect(find.textContaining('You hold only 2'), findsOneWidget);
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

class _MemWallet implements WalletRepository {
  _MemWallet(this.balance);
  Decimal balance;

  @override
  Future<Decimal> loadBalance() async => balance;

  @override
  Future<void> saveBalance(Decimal b) async => balance = b;
}

class _MemHoldings implements HoldingsRepository {
  _MemHoldings(this.items);
  List<Holding> items;

  @override
  Future<List<Holding>> load() async => items;

  @override
  Future<void> save(List<Holding> holdings) async => items = holdings;
}
