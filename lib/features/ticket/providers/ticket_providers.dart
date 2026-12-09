import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../services/market_feed/quote_providers.dart';
import '../../../shared/models/enums.dart';
import '../../holdings/providers/holdings_providers.dart';
import '../../orders/providers/orders_providers.dart';
import '../../wallet/providers/wallet_providers.dart';
import '../domain/order_executor.dart';
import '../domain/order_validators.dart';

final orderValidatorsProvider = Provider<OrderValidators>((ref) {
  return const OrderValidators();
});

final orderExecutorProvider = Provider<OrderExecutor>((ref) {
  return OrderExecutor(validators: ref.watch(orderValidatorsProvider));
});

/// Serialises order submissions across the app.
final orderSubmitLockProvider = StateProvider<bool>((ref) => false);

class TicketFormState {
  const TicketFormState({required this.side, required this.quantityText});

  final OrderSide side;
  final String quantityText;

  TicketFormState copyWith({OrderSide? side, String? quantityText}) {
    return TicketFormState(
      side: side ?? this.side,
      quantityText: quantityText ?? this.quantityText,
    );
  }
}

final ticketFormProvider = StateProvider.family<TicketFormState, String>((
  ref,
  symbol,
) {
  return const TicketFormState(side: OrderSide.buy, quantityText: '');
});

String? ticketValidationMessage(WidgetRef ref, String symbol) {
  final form = ref.watch(ticketFormProvider(symbol));
  final ltp = ref.watch(quoteProvider(symbol))?.ltp ?? Decimal.zero;
  final wallet = ref.watch(walletBalanceProvider).valueOrNull ?? Decimal.zero;
  final holdings = ref.watch(holdingsProvider).valueOrNull ?? const [];
  final held =
      holdings
          .where((h) => h.symbol == symbol)
          .map((h) => h.quantity)
          .firstOrNull ??
      0;
  return ref
      .watch(orderValidatorsProvider)
      .validate(
        quantityText: form.quantityText,
        side: form.side,
        ltp: ltp,
        walletBalance: wallet,
        heldQuantity: held,
      );
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final i = iterator;
    return i.moveNext() ? i.current : null;
  }
}

/// Submits using the LATEST LTP from the feed store at call time.
Future<OrderExecutionResult> submitTicket({
  required WidgetRef ref,
  required String symbol,
}) async {
  if (ref.read(orderSubmitLockProvider)) {
    throw const OrderInProgressFailure();
  }
  ref.read(orderSubmitLockProvider.notifier).state = true;
  try {
    final form = ref.read(ticketFormProvider(symbol));
    final feed = ref.read(marketFeedProvider);
    final ltp = feed.quoteFor(symbol)?.ltp;
    if (ltp == null) {
      throw const ValidationFailure('Price unavailable');
    }
    final wallet = ref.read(walletBalanceProvider.notifier).valueOrStarting;
    final holdings = ref.read(holdingsProvider).valueOrNull ?? const [];
    final result = ref
        .read(orderExecutorProvider)
        .execute(
          symbol: symbol,
          side: form.side,
          quantityText: form.quantityText,
          ltp: ltp,
          walletBalance: wallet,
          holdings: holdings,
        );
    await ref
        .read(walletBalanceProvider.notifier)
        .setBalance(result.walletBalance);
    await ref.read(holdingsProvider.notifier).replaceAll(result.holdings);
    await ref.read(ordersProvider.notifier).prepend(result.order);
    return result;
  } finally {
    ref.read(orderSubmitLockProvider.notifier).state = false;
  }
}
