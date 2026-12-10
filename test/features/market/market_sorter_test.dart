import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tick_trade/features/market/domain/market_sorter.dart';
import 'package:tick_trade/shared/models/quote.dart';
import 'package:tick_trade/shared/models/quote_sort.dart';

void main() {
  const sorter = MarketSorter();

  Quote q(String symbol, String ltp, String prev) {
    return Quote.seed(
      symbol: symbol,
      ltp: Decimal.parse(ltp),
      previousClose: Decimal.parse(prev),
    );
  }

  test('sorts by change percent descending', () {
    final sorted = sorter.sort(
      [
        q('A', '110', '100'), // +10%
        q('B', '105', '100'), // +5%
        q('C', '90', '100'), // -10%
      ],
      field: QuoteSortField.changePercent,
      ascending: false,
    );
    expect(sorted.map((e) => e.symbol), ['A', 'B', 'C']);
  });

  test('sorts by symbol ascending', () {
    final sorted = sorter.sort(
      [q('TCS', '1', '1'), q('INFY', '1', '1'), q('RELIANCE', '1', '1')],
      field: QuoteSortField.symbol,
      ascending: true,
    );
    expect(sorted.map((e) => e.symbol), ['INFY', 'RELIANCE', 'TCS']);
  });
}
