import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tick_trade/core/errors/failures.dart';
import 'package:tick_trade/features/holdings/data/holding.dart';
import 'package:tick_trade/features/ticket/domain/order_executor.dart';
import 'package:tick_trade/features/ticket/domain/order_validators.dart';
import 'package:tick_trade/features/ticket/domain/weighted_average.dart';
import 'package:tick_trade/shared/models/enums.dart';

void main() {
  group('weightedAverageCost', () {
    test('computes half-up average', () {
      final avg = weightedAverageCost(
        oldQty: 2,
        oldAvg: Decimal.parse('100.00'),
        buyQty: 1,
        buyPrice: Decimal.parse('130.00'),
      );
      expect(avg, Decimal.parse('110.00'));
    });
  });

  group('OrderValidators', () {
    const v = OrderValidators();

    test('rejects empty zero negative fractional', () {
      expect(v.validate(
        quantityText: '',
        side: OrderSide.buy,
        ltp: Decimal.parse('100'),
        walletBalance: Decimal.parse('1000'),
        heldQuantity: 0,
      ), isNotNull);
      expect(v.validate(
        quantityText: '0',
        side: OrderSide.buy,
        ltp: Decimal.parse('100'),
        walletBalance: Decimal.parse('1000'),
        heldQuantity: 0,
      ), isNotNull);
      expect(v.validate(
        quantityText: '-1',
        side: OrderSide.buy,
        ltp: Decimal.parse('100'),
        walletBalance: Decimal.parse('1000'),
        heldQuantity: 0,
      ), isNotNull);
      expect(v.validate(
        quantityText: '1.5',
        side: OrderSide.buy,
        ltp: Decimal.parse('100'),
        walletBalance: Decimal.parse('1000'),
        heldQuantity: 0,
      ), contains('whole'));
    });

    test('insufficient balance and oversell messages', () {
      final bal = v.validate(
        quantityText: '10',
        side: OrderSide.buy,
        ltp: Decimal.parse('100'),
        walletBalance: Decimal.parse('50'),
        heldQuantity: 0,
      );
      expect(bal, contains('Insufficient balance'));

      final sell = v.validate(
        quantityText: '5',
        side: OrderSide.sell,
        ltp: Decimal.parse('100'),
        walletBalance: Decimal.parse('1000'),
        heldQuantity: 2,
      );
      expect(sell, contains('You hold only 2'));
    });
  });

  group('OrderExecutor', () {
    final executor = OrderExecutor(
      clock: () => DateTime.utc(2024, 1, 1),
    );

    test('buy deducts wallet and creates holding', () {
      final result = executor.execute(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantityText: '3',
        ltp: Decimal.parse('1234.55'),
        walletBalance: Decimal.parse('1000000'),
        holdings: const [],
      );
      expect(result.order.orderValue, Decimal.parse('3703.65'));
      expect(
        result.walletBalance,
        Decimal.parse('1000000') - Decimal.parse('3703.65'),
      );
      expect(result.holdings.single.quantity, 3);
      expect(result.holdings.single.avgCost, Decimal.parse('1234.55'));
    });

    test('buy updates weighted average', () {
      final existing = Holding(
        symbol: 'TCS',
        quantity: 2,
        avgCost: Decimal.parse('100.00'),
      );
      final result = executor.execute(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantityText: '1',
        ltp: Decimal.parse('130.00'),
        walletBalance: Decimal.parse('100000'),
        holdings: [existing],
      );
      expect(result.holdings.single.quantity, 3);
      expect(result.holdings.single.avgCost, Decimal.parse('110.00'));
    });

    test('insufficient balance throws', () {
      expect(
        () => executor.execute(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantityText: '10',
          ltp: Decimal.parse('1000'),
          walletBalance: Decimal.parse('100'),
          holdings: const [],
        ),
        throwsA(isA<InsufficientBalance>()),
      );
    });

    test('oversell throws', () {
      expect(
        () => executor.execute(
          symbol: 'TCS',
          side: OrderSide.sell,
          quantityText: '5',
          ltp: Decimal.parse('100'),
          walletBalance: Decimal.parse('1000'),
          holdings: [
            Holding(
              symbol: 'TCS',
              quantity: 2,
              avgCost: Decimal.parse('90'),
            ),
          ],
        ),
        throwsA(isA<InsufficientHoldings>()),
      );
    });

    test('sell to zero removes holding and credits wallet', () {
      final result = executor.execute(
        symbol: 'TCS',
        side: OrderSide.sell,
        quantityText: '2',
        ltp: Decimal.parse('110.00'),
        walletBalance: Decimal.parse('1000.00'),
        holdings: [
          Holding(
            symbol: 'TCS',
            quantity: 2,
            avgCost: Decimal.parse('100.00'),
          ),
        ],
      );
      expect(result.holdings, isEmpty);
      expect(result.walletBalance, Decimal.parse('1220.00'));
    });

    test('atomicity: failed sell leaves inputs conceptually unchanged', () {
      final holdings = [
        Holding(
          symbol: 'TCS',
          quantity: 1,
          avgCost: Decimal.parse('100'),
        ),
      ];
      final wallet = Decimal.parse('500');
      expect(
        () => executor.execute(
          symbol: 'TCS',
          side: OrderSide.sell,
          quantityText: '9',
          ltp: Decimal.parse('100'),
          walletBalance: wallet,
          holdings: holdings,
        ),
        throwsA(isA<InsufficientHoldings>()),
      );
      expect(holdings.single.quantity, 1);
      expect(wallet, Decimal.parse('500'));
    });
  });
}
