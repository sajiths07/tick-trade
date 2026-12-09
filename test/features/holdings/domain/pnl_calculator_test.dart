import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tick_trade/features/holdings/data/holding.dart';
import 'package:tick_trade/features/holdings/domain/holdings_sorter.dart';
import 'package:tick_trade/features/holdings/domain/pnl_calculator.dart';

void main() {
  const calc = PnlCalculator();
  const sorter = HoldingsSorter();

  test('aggregate summary equals sum of rows', () {
    final holdings = [
      Holding(
        symbol: 'TCS',
        quantity: 2,
        avgCost: Decimal.parse('100.00'),
      ),
      Holding(
        symbol: 'INFY',
        quantity: 3,
        avgCost: Decimal.parse('200.00'),
      ),
    ];
    final ltps = {
      'TCS': Decimal.parse('110.00'),
      'INFY': Decimal.parse('190.00'),
    };
    final rows = calc.rows(holdings, ltps);
    final summary = calc.summaryFromRows(rows);

    final sumInvested = rows.fold<Decimal>(
      Decimal.zero,
      (a, r) => a + r.invested,
    );
    final sumCurrent = rows.fold<Decimal>(
      Decimal.zero,
      (a, r) => a + r.currentValue,
    );
    final sumPnl = rows.fold<Decimal>(
      Decimal.zero,
      (a, r) => a + r.pnl,
    );

    expect(summary.totalInvested, sumInvested);
    expect(summary.currentValue, sumCurrent);
    expect(summary.totalPnl, sumPnl);
  });

  test('default sort is P&L descending', () {
    final rows = [
      HoldingPnl(
        symbol: 'A',
        quantity: 1,
        avgCost: Decimal.one,
        ltp: Decimal.one,
        invested: Decimal.one,
        currentValue: Decimal.one,
        pnl: Decimal.parse('-10'),
        pnlPercent: Decimal.parse('-10'),
      ),
      HoldingPnl(
        symbol: 'B',
        quantity: 1,
        avgCost: Decimal.one,
        ltp: Decimal.one,
        invested: Decimal.one,
        currentValue: Decimal.one,
        pnl: Decimal.parse('50'),
        pnlPercent: Decimal.parse('50'),
      ),
      HoldingPnl(
        symbol: 'C',
        quantity: 1,
        avgCost: Decimal.one,
        ltp: Decimal.one,
        invested: Decimal.one,
        currentValue: Decimal.one,
        pnl: Decimal.parse('5'),
        pnlPercent: Decimal.parse('5'),
      ),
    ];
    final sorted = sorter.sort(
      rows,
      field: HoldingsSortField.pnl,
      ascending: false,
    );
    expect(sorted.map((r) => r.symbol).toList(), ['B', 'C', 'A']);
  });
}
