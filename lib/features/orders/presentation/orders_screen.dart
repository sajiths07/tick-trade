import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/price_colors.dart';
import '../../../core/utils/money_format.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../providers/orders_providers.dart';

final _timeFormat = DateFormat('dd MMM yyyy, HH:mm:ss');

/// Order history newest-first.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncOrders = ref.watch(ordersProvider);

    return asyncOrders.when(
      loading: () => const LoadingState(message: 'Loading orders'),
      error: (e, _) => ErrorState(
        message: e.toString(),
        onRetry: () => ref.read(ordersProvider.notifier).reload(),
      ),
      data: (orders) {
        if (orders.isEmpty) {
          return const EmptyState(
            message: 'No orders yet. Place a trade from Market or Watchlists.',
            icon: Icons.receipt_long_outlined,
          );
        }
        return ListView.separated(
          itemCount: orders.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final order = orders[index];
            final isBuy = order.side == OrderSide.buy;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: isBuy
                    ? PriceColors.up.withValues(alpha: 0.15)
                    : PriceColors.down.withValues(alpha: 0.15),
                child: Text(
                  isBuy ? 'B' : 'S',
                  style: TextStyle(
                    color: isBuy ? PriceColors.up : PriceColors.down,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                '${order.side.name.toUpperCase()} ${order.quantity} ${order.symbol}',
              ),
              subtitle: Text(
                '${formatInr(order.executedPrice)} · '
                '${_timeFormat.format(order.timestamp.toLocal())}',
              ),
              trailing: Text(
                formatInr(order.orderValue),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              isThreeLine: false,
            );
          },
        );
      },
    );
  }
}
