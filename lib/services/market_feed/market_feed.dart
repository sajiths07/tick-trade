import 'dart:async';
import 'dart:math';

import 'package:decimal/decimal.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/stocks.dart';
import '../../core/utils/decimal_utils.dart';
import '../../shared/models/enums.dart';
import '../../shared/models/quote.dart';
import '../../shared/models/stock.dart';
import 'feed_config.dart';

typedef Clock = DateTime Function();

/// Mock market-data feed — the single source of live prices for TickTrade.
///
/// Ticks are generated continuously (random walk + mean reversion), buffered,
/// and flushed in one batched update so UI listeners are not notified per tick.
class MarketFeed {
  MarketFeed({
    List<Stock>? stocks,
    double this._ticksPerSecondPerStock = defaultTicksPerSecondPerStock,
    this.clock = DateTime.now,
    Random? random,
    this.flushInterval = feedFlushInterval,
    Timer Function(Duration, void Function(Timer))? periodicTimer,
  }) : _stocks = List<Stock>.unmodifiable(stocks ?? kSeedStocks),
       _random = random ?? Random(),
       _periodicTimer = periodicTimer ?? Timer.periodic {
    for (final stock in _stocks) {
      _quotes[stock.symbol] = Quote.seed(
        symbol: stock.symbol,
        ltp: stock.previousClose,
        previousClose: stock.previousClose,
        timestamp: clock(),
      );
      _anchors[stock.symbol] = stock.previousClose;
    }
  }

  final List<Stock> _stocks;
  final Clock clock;
  final Random _random;
  final Duration flushInterval;
  final Timer Function(Duration duration, void Function(Timer timer))
  _periodicTimer;

  final Map<String, Quote> _quotes = {};
  final Map<String, Decimal> _anchors = {};
  final Map<String, Quote> _pending = {};

  final StreamController<Set<String>> _updates =
      StreamController<Set<String>>.broadcast();

  Timer? _tickTimer;
  Timer? _flushTimer;
  bool _started = false;
  double _ticksPerSecondPerStock;
  int _tickCountWindow = 0;
  int _measuredTicksPerSec = 0;
  Timer? _tpsTimer;
  int _globalSequence = 0;

  /// Latest quote snapshot for [symbol], or null if unknown.
  Quote? quoteFor(String symbol) => _quotes[symbol];

  /// Unmodifiable view of the latest quotes.
  Map<String, Quote> get quotes => Map.unmodifiable(_quotes);

  /// Symbols that changed on each batched flush.
  Stream<Set<String>> get updates => _updates.stream;

  double get ticksPerSecondPerStock => _ticksPerSecondPerStock;

  /// Rolling measured ticks/sec across all stocks (for the debug sheet).
  int get measuredTicksPerSec => _measuredTicksPerSec;

  List<String> get symbols =>
      List<String>.unmodifiable(_stocks.map((s) => s.symbol));

  /// Start emitting ticks. Idempotent.
  void start() {
    if (_started) return;
    _started = true;
    _restartTickTimer();
    _flushTimer = _periodicTimer(flushInterval, (_) => flush());
    _tpsTimer = _periodicTimer(const Duration(seconds: 1), (_) {
      _measuredTicksPerSec = _tickCountWindow;
      _tickCountWindow = 0;
    });
  }

  /// Stop timers. Safe to call multiple times.
  void stop() {
    _tickTimer?.cancel();
    _flushTimer?.cancel();
    _tpsTimer?.cancel();
    _tickTimer = null;
    _flushTimer = null;
    _tpsTimer = null;
    _started = false;
  }

  /// Change tick rate live without restarting the app.
  void setTicksPerSecondPerStock(double value) {
    final clamped = value <= 0 ? defaultTicksPerSecondPerStock : value;
    if (clamped == _ticksPerSecondPerStock) return;
    _ticksPerSecondPerStock = clamped;
    if (_started) _restartTickTimer();
  }

  void _restartTickTimer() {
    _tickTimer?.cancel();
    final perStock = _ticksPerSecondPerStock;
    final totalRate = perStock * _stocks.length;
    // Fire often enough to distribute ticks; at least every 50ms.
    final intervalMs = max(5, (1000 / max(totalRate, 1)).floor());
    final interval = Duration(milliseconds: intervalMs);
    _tickTimer = _periodicTimer(interval, (_) => _onTickPulse());
  }

  void _onTickPulse() {
    if (_stocks.isEmpty) return;
    final perStock = _ticksPerSecondPerStock;
    final totalRate = perStock * _stocks.length;
    final intervalMs = max(5, (1000 / max(totalRate, 1)).floor());
    // Expected ticks this pulse ≈ totalRate * interval.
    final expected = max(1, (totalRate * intervalMs / 1000).round());
    for (var i = 0; i < expected; i++) {
      final stock = _stocks[_random.nextInt(_stocks.length)];
      _generateTick(stock);
    }
  }

  void _generateTick(Stock stock) {
    final current = _quotes[stock.symbol]!;
    final anchor = _anchors[stock.symbol]!;
    final next = _nextPrice(current.ltp, anchor);
    if (next == current.ltp) return;

    _globalSequence++;
    _tickCountWindow++;
    final direction = next > current.ltp
        ? PriceDirection.up
        : PriceDirection.down;
    final change = next - current.previousClose;
    final changePercent = current.previousClose == Decimal.zero
        ? Decimal.zero
        : roundHalfUp(
            (change / current.previousClose).toDecimal(
                  scaleOnInfinitePrecision: 20,
                ) *
                Decimal.fromInt(100),
          );

    _pending[stock.symbol] = current.copyWith(
      ltp: next,
      change: change,
      changePercent: changePercent,
      lastDirection: direction,
      sequence: _globalSequence,
      timestamp: clock(),
    );
  }

  Decimal _nextPrice(Decimal ltp, Decimal anchor) {
    // Small random % move (~±0.15%) plus mild pull toward the anchor.
    final noise = (_random.nextDouble() - 0.5) * 0.003;
    final reversion =
        ((anchor - ltp) / anchor).toDouble() * 0.05 * _random.nextDouble();
    final factor = 1.0 + noise + reversion;
    final raw = ltp * Decimal.parse(factor.toStringAsFixed(8));
    var snapped = snapToTick(raw, kTickSize);
    final floor = roundHalfUp(anchor * kPriceFloorRatio);
    if (snapped < floor) {
      snapped = snapToTick(floor, kTickSize);
    }
    if (snapped <= Decimal.zero) {
      snapped = kTickSize;
    }
    return snapped;
  }

  /// Publish buffered ticks. Called by the flush timer; exposed for tests.
  void flush() {
    if (_pending.isEmpty) return;
    final changed = <String>{};
    _pending.forEach((symbol, quote) {
      _quotes[symbol] = quote;
      changed.add(symbol);
    });
    _pending.clear();
    if (!_updates.isClosed) {
      _updates.add(changed);
    }
  }

  /// Force a deterministic tick for tests.
  void debugInjectPrice(String symbol, Decimal ltp) {
    final current = _quotes[symbol];
    if (current == null) return;
    final direction = ltp > current.ltp
        ? PriceDirection.up
        : ltp < current.ltp
        ? PriceDirection.down
        : PriceDirection.none;
    final change = ltp - current.previousClose;
    final changePercent = current.previousClose == Decimal.zero
        ? Decimal.zero
        : roundHalfUp(
            (change / current.previousClose).toDecimal(
                  scaleOnInfinitePrecision: 20,
                ) *
                Decimal.fromInt(100),
          );
    _globalSequence++;
    _pending[symbol] = current.copyWith(
      ltp: ltp,
      change: change,
      changePercent: changePercent,
      lastDirection: direction,
      sequence: _globalSequence,
      timestamp: clock(),
    );
  }

  void dispose() {
    stop();
    unawaited(_updates.close());
  }
}
