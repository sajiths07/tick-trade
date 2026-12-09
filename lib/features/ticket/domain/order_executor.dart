import 'package:decimal/decimal.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/failures.dart';
import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/money_format.dart';
import '../../../shared/models/enums.dart';
import '../../holdings/data/holding.dart';
import '../data/order.dart';
import 'order_validators.dart';
import 'weighted_average.dart';

/// Result of a successful atomic market order.
class OrderExecutionResult {
  const OrderExecutionResult({
    required this.order,
    required this.walletBalance,
    required this.holdings,
  });

  final Order order;
  final Decimal walletBalance;
  final List<Holding> holdings;
}

/// Atomic buy/sell execution against wallet + holdings (pure domain).
class OrderExecutor {
  OrderExecutor({
    OrderValidators? validators,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _validators = validators ?? const OrderValidators(),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  final OrderValidators _validators;
  final Uuid _uuid;
  final DateTime Function() _clock;
  bool _busy = false;

  /// Executes a market order at [ltp]. Throws typed [AppFailure]s on reject.
  OrderExecutionResult execute({
    required String symbol,
    required OrderSide side,
    required String quantityText,
    required Decimal ltp,
    required Decimal walletBalance,
    required List<Holding> holdings,
  }) {
    if (_busy) throw const OrderInProgressFailure();
    _busy = true;
    try {
      final qty = _validators.parseQuantity(quantityText);
      final orderValue = moneyTimesQty(ltp, qty);
      final held = holdings.where((h) => h.symbol == symbol).firstOrNull;

      if (side == OrderSide.buy) {
        if (orderValue > walletBalance) {
          throw InsufficientBalance(
            needed: formatInr(orderValue),
            available: formatInr(walletBalance),
          );
        }
        final nextHoldings = _applyBuy(
          holdings: holdings,
          symbol: symbol,
          qty: qty,
          price: ltp,
          existing: held,
        );
        final order = _buildOrder(
          symbol: symbol,
          side: side,
          qty: qty,
          ltp: ltp,
          orderValue: orderValue,
        );
        return OrderExecutionResult(
          order: order,
          walletBalance: roundHalfUp(walletBalance - orderValue),
          holdings: nextHoldings,
        );
      }

      // Sell
      if (held == null || held.quantity <= 0) {
        throw NoHoldings(symbol);
      }
      if (qty > held.quantity) {
        throw InsufficientHoldings(held: held.quantity, requested: qty);
      }
      final nextHoldings = _applySell(
        holdings: holdings,
        symbol: symbol,
        qty: qty,
        existing: held,
      );
      final order = _buildOrder(
        symbol: symbol,
        side: side,
        qty: qty,
        ltp: ltp,
        orderValue: orderValue,
      );
      return OrderExecutionResult(
        order: order,
        walletBalance: roundHalfUp(walletBalance + orderValue),
        holdings: nextHoldings,
      );
    } finally {
      _busy = false;
    }
  }

  List<Holding> _applyBuy({
    required List<Holding> holdings,
    required String symbol,
    required int qty,
    required Decimal price,
    required Holding? existing,
  }) {
    if (existing == null) {
      return [
        ...holdings,
        Holding(symbol: symbol, quantity: qty, avgCost: roundHalfUp(price)),
      ];
    }
    final avg = weightedAverageCost(
      oldQty: existing.quantity,
      oldAvg: existing.avgCost,
      buyQty: qty,
      buyPrice: price,
    );
    return holdings
        .map(
          (h) => h.symbol == symbol
              ? h.copyWith(quantity: h.quantity + qty, avgCost: avg)
              : h,
        )
        .toList();
  }

  List<Holding> _applySell({
    required List<Holding> holdings,
    required String symbol,
    required int qty,
    required Holding existing,
  }) {
    final remaining = existing.quantity - qty;
    if (remaining == 0) {
      return holdings.where((h) => h.symbol != symbol).toList();
    }
    return holdings
        .map(
          (h) => h.symbol == symbol ? h.copyWith(quantity: remaining) : h,
        )
        .toList();
  }

  Order _buildOrder({
    required String symbol,
    required OrderSide side,
    required int qty,
    required Decimal ltp,
    required Decimal orderValue,
  }) {
    return Order(
      id: _uuid.v4(),
      symbol: symbol,
      side: side,
      quantity: qty,
      executedPrice: roundHalfUp(ltp),
      orderValue: orderValue,
      timestamp: _clock(),
      status: OrderStatus.filled,
    );
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    if (iterator.moveNext()) return iterator.current;
    return null;
  }
}
