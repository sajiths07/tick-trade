import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

import '../../core/utils/decimal_utils.dart';
import 'enums.dart';

/// Live market quote for a single symbol.
class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
    required this.change,
    required this.changePercent,
    required this.lastDirection,
    required this.sequence,
    required this.timestamp,
  });

  final String symbol;
  final Decimal ltp;
  final Decimal previousClose;
  final Decimal change;
  final Decimal changePercent;
  final PriceDirection lastDirection;
  final int sequence;
  final DateTime timestamp;

  factory Quote.seed({
    required String symbol,
    required Decimal ltp,
    required Decimal previousClose,
    DateTime? timestamp,
  }) {
    final change = ltp - previousClose;
    final changePercent = previousClose == Decimal.zero
        ? Decimal.zero
        : roundHalfUp(
            (change / previousClose).toDecimal(scaleOnInfinitePrecision: 20) *
                Decimal.fromInt(100),
          );
    return Quote(
      symbol: symbol,
      ltp: ltp,
      previousClose: previousClose,
      change: change,
      changePercent: changePercent,
      lastDirection: PriceDirection.none,
      sequence: 0,
      timestamp: timestamp ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Quote copyWith({
    Decimal? ltp,
    Decimal? change,
    Decimal? changePercent,
    PriceDirection? lastDirection,
    int? sequence,
    DateTime? timestamp,
  }) {
    return Quote(
      symbol: symbol,
      ltp: ltp ?? this.ltp,
      previousClose: previousClose,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
      lastDirection: lastDirection ?? this.lastDirection,
      sequence: sequence ?? this.sequence,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
    symbol,
    ltp,
    previousClose,
    change,
    changePercent,
    lastDirection,
    sequence,
    timestamp,
  ];
}
