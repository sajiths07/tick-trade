import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tick_trade/core/constants/stocks.dart';
import 'package:tick_trade/services/market_feed/market_feed.dart';
import 'package:tick_trade/shared/models/enums.dart';

void main() {
  group('MarketFeed', () {
    test('seeds all symbols at previousClose', () {
      final feed = MarketFeed(periodicTimer: _noopPeriodic);
      expect(feed.quotes.length, kSeedStocks.length);
      for (final stock in kSeedStocks) {
        expect(feed.quoteFor(stock.symbol)!.ltp, stock.previousClose);
      }
      feed.dispose();
    });

    test('flush publishes only changed symbols once', () async {
      final feed = MarketFeed(periodicTimer: _noopPeriodic);
      final batches = <Set<String>>[];
      final sub = feed.updates.listen(batches.add);

      feed.debugInjectPrice('TCS', Decimal.parse('4101.00'));
      feed.debugInjectPrice('INFY', Decimal.parse('1851.00'));
      expect(batches, isEmpty);

      feed.flush();
      await Future<void>.delayed(Duration.zero);

      expect(batches.length, 1);
      expect(batches.first, {'TCS', 'INFY'});
      expect(feed.quoteFor('TCS')!.ltp, Decimal.parse('4101.00'));
      expect(feed.quoteFor('TCS')!.lastDirection, PriceDirection.up);

      await sub.cancel();
      feed.dispose();
    });

    test('setTicksPerSecondPerStock applies live', () {
      final timers = <_FakeTimer>[];
      final feed = MarketFeed(
        ticksPerSecondPerStock: 1,
        periodicTimer: (duration, callback) {
          final t = _FakeTimer(duration, callback);
          timers.add(t);
          return t;
        },
      );
      feed.start();
      expect(feed.ticksPerSecondPerStock, 1);

      feed.setTicksPerSecondPerStock(5);
      expect(feed.ticksPerSecondPerStock, 5);
      expect(timers.length, greaterThanOrEqualTo(3));

      feed.dispose();
    });

    test('generated prices stay on tick size and above floor', () {
      final ticks = <_FakeTimer>[];
      final live = MarketFeed(
        periodicTimer: (d, cb) {
          final t = _FakeTimer(d, cb);
          ticks.add(t);
          return t;
        },
      );
      live.start();
      final tickTimer = ticks.first;
      for (var i = 0; i < 200; i++) {
        tickTimer.fire();
      }
      live.flush();
      final tickSize = Decimal.parse('0.05');
      for (final stock in kSeedStocks) {
        final q = live.quoteFor(stock.symbol)!;
        final steps = q.ltp / tickSize;
        expect(
          steps.toDecimal(scaleOnInfinitePrecision: 8),
          steps.toDecimal(scaleOnInfinitePrecision: 8).round(),
        );
        final floor = stock.previousClose * Decimal.parse('0.5');
        expect(q.ltp >= floor, isTrue);
      }
      live.dispose();
    });
  });
}

Timer _noopPeriodic(Duration duration, void Function(Timer timer) callback) {
  return _FakeTimer(duration, callback);
}

class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this.callback);

  final Duration duration;
  final void Function(Timer timer) callback;
  bool _isActive = true;

  void fire() {
    if (_isActive) callback(this);
  }

  @override
  void cancel() => _isActive = false;

  @override
  bool get isActive => _isActive;

  @override
  int get tick => 0;
}
