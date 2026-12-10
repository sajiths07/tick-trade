import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// One OHLC candle for the simulated chart.
class Candle extends Equatable {
  const Candle({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.time,
  });

  final Decimal open;
  final Decimal high;
  final Decimal low;
  final Decimal close;

  /// Bucket start time for this candle.
  final DateTime time;

  bool get isBullish => close >= open;

  Candle copyWith({
    Decimal? open,
    Decimal? high,
    Decimal? low,
    Decimal? close,
    DateTime? time,
  }) {
    return Candle(
      open: open ?? this.open,
      high: high ?? this.high,
      low: low ?? this.low,
      close: close ?? this.close,
      time: time ?? this.time,
    );
  }

  /// Apply a live tick — only high / low / close move; open stays fixed.
  Candle applyTick(Decimal price) {
    final high = price > this.high ? price : this.high;
    final low = price < this.low ? price : this.low;
    return copyWith(high: high, low: low, close: price);
  }

  @override
  List<Object?> get props => [open, high, low, close, time];
}
