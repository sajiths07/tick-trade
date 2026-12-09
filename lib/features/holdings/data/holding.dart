import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

import '../../../core/utils/decimal_utils.dart';

/// A position held in a single symbol.
class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgCost,
  });

  final String symbol;
  final int quantity;
  final Decimal avgCost;

  Decimal get invested => moneyTimesQty(avgCost, quantity);

  Holding copyWith({int? quantity, Decimal? avgCost}) {
    return Holding(
      symbol: symbol,
      quantity: quantity ?? this.quantity,
      avgCost: avgCost ?? this.avgCost,
    );
  }

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'avgCost': decimalToStorage(avgCost),
  };

  static Holding? tryFromJson(Map<String, dynamic> json) {
    final symbol = json['symbol'] as String?;
    final qtyRaw = json['quantity'];
    final avg = tryParseDecimal(json['avgCost'] as String?);
    if (symbol == null || symbol.isEmpty || avg == null) return null;
    final qty = qtyRaw is int
        ? qtyRaw
        : qtyRaw is num
        ? qtyRaw.toInt()
        : int.tryParse('$qtyRaw');
    if (qty == null || qty <= 0) return null;
    return Holding(symbol: symbol, quantity: qty, avgCost: roundHalfUp(avg));
  }

  @override
  List<Object?> get props => [symbol, quantity, avgCost];
}
