import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tick_trade/features/chart/domain/candle_generator.dart';

void main() {
  const gen = CandleGenerator();
  final now = DateTime.utc(2026, 1, 1, 12, 7);

  test('history is stable and independent of LTP', () {
    final prev = Decimal.parse('2900.00');
    final a = gen.generateHistory(
      symbol: 'RELIANCE',
      previousClose: prev,
      interval: ChartInterval.m15,
      now: now,
    );
    final b = gen.generateHistory(
      symbol: 'RELIANCE',
      previousClose: prev,
      interval: ChartInterval.m15,
      now: now,
    );

    expect(a.length, ChartInterval.m15.historyCount);
    expect(a, b);
    for (final c in a) {
      expect(c.high >= c.low, isTrue);
      expect(c.high >= c.open, isTrue);
      expect(c.high >= c.close, isTrue);
      expect(c.low <= c.open, isTrue);
      expect(c.low <= c.close, isTrue);
    }
  });

  test('applyTick updates only the live candle', () {
    final series = LiveCandleSeries.bootstrap(
      symbol: 'TCS',
      previousClose: Decimal.parse('4100'),
      ltp: Decimal.parse('4110'),
      interval: ChartInterval.m15,
      now: now,
    );
    final before = series.candles;
    final historyBefore = before.sublist(0, before.length - 1);

    series.applyTick(Decimal.parse('4125'), now: now);
    final after = series.candles;
    final historyAfter = after.sublist(0, after.length - 1);

    expect(historyAfter, historyBefore);
    expect(after.last.close, Decimal.parse('4125'));
    expect(after.last.open, before.last.open);
    expect(after.last.high >= Decimal.parse('4125'), isTrue);
  });

  test('new bucket closes live candle and starts a fresh one', () {
    final series = LiveCandleSeries.bootstrap(
      symbol: 'INFY',
      previousClose: Decimal.parse('1850'),
      ltp: Decimal.parse('1855'),
      interval: ChartInterval.m15,
      now: now,
    );
    final openOfLive = series.live.open;
    final nextBucket = now.add(const Duration(minutes: 15));

    series.applyTick(Decimal.parse('1860'), now: nextBucket);

    expect(series.live.time, alignCandleBucket(nextBucket, ChartInterval.m15.step));
    expect(series.live.open, isNot(openOfLive)); // rolled from prior close
    expect(series.live.close, Decimal.parse('1860'));
    expect(series.candles.length, ChartInterval.m15.historyCount + 1);
  });
}
