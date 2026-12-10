import 'dart:math';

import 'package:decimal/decimal.dart';

import '../../../core/utils/decimal_utils.dart';
import 'candle.dart';

enum ChartInterval { m5, m15, h1, d1 }

extension ChartIntervalX on ChartInterval {
  String get label => switch (this) {
    ChartInterval.m5 => '5m',
    ChartInterval.m15 => '15m',
    ChartInterval.h1 => '1H',
    ChartInterval.d1 => '1D',
  };

  Duration get step => switch (this) {
    ChartInterval.m5 => const Duration(minutes: 5),
    ChartInterval.m15 => const Duration(minutes: 15),
    ChartInterval.h1 => const Duration(hours: 1),
    ChartInterval.d1 => const Duration(days: 1),
  };

  /// Closed historical candles kept on screen (live candle is separate).
  int get historyCount => switch (this) {
    ChartInterval.m5 => 47,
    ChartInterval.m15 => 47,
    ChartInterval.h1 => 47,
    ChartInterval.d1 => 39,
  };
}

/// Align [time] down to the start of its interval bucket.
DateTime alignCandleBucket(DateTime time, Duration step) {
  final ms = step.inMilliseconds;
  final aligned = (time.millisecondsSinceEpoch ~/ ms) * ms;
  return DateTime.fromMillisecondsSinceEpoch(
    aligned,
    isUtc: time.isUtc,
  );
}

/// Builds a fixed historical OHLC series (does not depend on live LTP).
class CandleGenerator {
  const CandleGenerator();

  /// Closed candles only — stable across price ticks for the same seed inputs.
  List<Candle> generateHistory({
    required String symbol,
    required Decimal previousClose,
    required ChartInterval interval,
    required DateTime now,
  }) {
    final seed = _seedFor(symbol, interval);
    final rng = Random(seed);
    final n = interval.historyCount;
    final step = interval.step;
    final liveBucket = alignCandleBucket(now, step);
    final lastClosedBucket = liveBucket.subtract(step);

    // Forward walk from previousClose; independent of current LTP.
    final closes = <Decimal>[];
    var price = previousClose;
    for (var i = 0; i < n; i++) {
      final shock = (rng.nextDouble() - 0.48) * 0.012;
      final revert = ((previousClose - price) / previousClose)
              .toDecimal(scaleOnInfinitePrecision: 20)
              .toDouble() *
          0.08;
      final next = price.toDouble() * (1 + shock + revert);
      price = roundHalfUp(Decimal.parse(next.toStringAsFixed(4)));
      if (price <= Decimal.zero) {
        price = roundHalfUp(previousClose * Decimal.parse('0.98'));
      }
      closes.add(price);
    }

    final candles = <Candle>[];
    for (var i = 0; i < closes.length; i++) {
      final close = closes[i];
      final open = i == 0 ? previousClose : closes[i - 1];
      final span = (close - open).abs();
      final wickUp = Decimal.parse(
        (rng.nextDouble() * (span.toDouble() + close.toDouble() * 0.004))
            .toStringAsFixed(4),
      );
      final wickDown = Decimal.parse(
        (rng.nextDouble() * (span.toDouble() + close.toDouble() * 0.004))
            .toStringAsFixed(4),
      );
      final high = roundHalfUp((close > open ? close : open) + wickUp);
      var low = roundHalfUp((close < open ? close : open) - wickDown);
      if (low <= Decimal.zero) {
        low = roundHalfUp(close * Decimal.parse('0.99'));
      }
      final time = lastClosedBucket.subtract(step * (n - 1 - i));
      candles.add(
        Candle(
          open: roundHalfUp(open),
          high: high,
          low: low,
          close: roundHalfUp(close),
          time: time,
        ),
      );
    }
    return candles;
  }

  /// New forming candle for the current bucket, seeded from [open] + [ltp].
  Candle startLiveCandle({
    required Decimal open,
    required Decimal ltp,
    required DateTime bucketStart,
  }) {
    final high = ltp > open ? ltp : open;
    final low = ltp < open ? ltp : open;
    return Candle(
      open: open,
      high: high,
      low: low,
      close: ltp,
      time: bucketStart,
    );
  }

  int _seedFor(String symbol, ChartInterval interval) {
    var hash = interval.index * 9973;
    for (final c in symbol.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return hash;
  }
}

/// Stateful candle series: history stays fixed; only the live candle updates.
class LiveCandleSeries {
  LiveCandleSeries._({
    required this.symbol,
    required this.interval,
    required List<Candle> history,
    required this._live,
  }) : _history = List<Candle>.from(history);

  factory LiveCandleSeries.bootstrap({
    required String symbol,
    required Decimal previousClose,
    required Decimal ltp,
    required ChartInterval interval,
    DateTime? now,
    CandleGenerator generator = const CandleGenerator(),
  }) {
    final clock = now ?? DateTime.now();
    final bucket = alignCandleBucket(clock, interval.step);
    final history = generator.generateHistory(
      symbol: symbol,
      previousClose: previousClose,
      interval: interval,
      now: clock,
    );
    final open = history.isEmpty ? previousClose : history.last.close;
    final live = generator.startLiveCandle(
      open: open,
      ltp: ltp,
      bucketStart: bucket,
    );
    return LiveCandleSeries._(
      symbol: symbol,
      interval: interval,
      history: history,
      live: live,
    );
  }

  final String symbol;
  final ChartInterval interval;
  final List<Candle> _history;
  Candle _live;
  static const _gen = CandleGenerator();

  Candle get live => _live;

  /// Closed history + current forming candle.
  List<Candle> get candles => [..._history, _live];

  /// Update only the live candle (or roll a new bucket when time advances).
  void applyTick(Decimal ltp, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    final bucket = alignCandleBucket(clock, interval.step);

    if (bucket.isAfter(_live.time)) {
      // Close previous live into history; start a fresh forming candle.
      _history.add(_live);
      while (_history.length > interval.historyCount) {
        _history.removeAt(0);
      }
      _live = _gen.startLiveCandle(
        open: _live.close,
        ltp: ltp,
        bucketStart: bucket,
      );
      return;
    }

    _live = _live.applyTick(ltp);
  }
}
