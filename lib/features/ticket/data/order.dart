import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../shared/models/enums.dart';

/// A recorded simulated market order.
class Order extends Equatable {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executedPrice,
    required this.orderValue,
    required this.timestamp,
    required this.status,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Decimal executedPrice;
  final Decimal orderValue;
  final DateTime timestamp;
  final OrderStatus status;

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'executedPrice': decimalToStorage(executedPrice),
    'orderValue': decimalToStorage(orderValue),
    'timestamp': timestamp.toIso8601String(),
    'status': status.name,
  };

  static Order? tryFromJson(Map<String, dynamic> json) {
    try {
      final id = json['id'] as String?;
      final symbol = json['symbol'] as String?;
      final sideName = json['side'] as String?;
      final statusName = json['status'] as String?;
      final qtyRaw = json['quantity'];
      final price = tryParseDecimal(json['executedPrice'] as String?);
      final value = tryParseDecimal(json['orderValue'] as String?);
      final tsRaw = json['timestamp'] as String?;
      if (id == null ||
          symbol == null ||
          sideName == null ||
          statusName == null ||
          price == null ||
          value == null ||
          tsRaw == null) {
        return null;
      }
      final qty = qtyRaw is int
          ? qtyRaw
          : qtyRaw is num
          ? qtyRaw.toInt()
          : int.tryParse('$qtyRaw');
      if (qty == null) return null;
      final side = OrderSide.values.byName(sideName);
      final status = OrderStatus.values.byName(statusName);
      return Order(
        id: id,
        symbol: symbol,
        side: side,
        quantity: qty,
        executedPrice: roundHalfUp(price),
        orderValue: roundHalfUp(value),
        timestamp: DateTime.parse(tsRaw),
        status: status,
      );
    } on Object {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    executedPrice,
    orderValue,
    timestamp,
    status,
  ];
}
