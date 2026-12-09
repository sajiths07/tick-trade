import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money_format.dart';
import '../../../shared/models/enums.dart';
import '../domain/order_executor.dart';

/// Post-trade confirmation with Done / View holdings actions.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.result});

  final OrderExecutionResult result;

  @override
  Widget build(BuildContext context) {
    final order = result.order;
    return Scaffold(
      appBar: AppBar(title: const Text('Order filled')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              '${order.side == OrderSide.buy ? 'Bought' : 'Sold'} '
              '${order.quantity} ${order.symbol}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            _row('Side', order.side.name.toUpperCase()),
            _row('Qty', '${order.quantity}'),
            _row('Price', formatInr(order.executedPrice)),
            _row('Value', formatInr(order.orderValue)),
            _row('Wallet', formatInr(result.walletBalance)),
            _row('Order id', order.id),
            _row('Time', order.timestamp.toLocal().toString()),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Done'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                // User lands on shell; Holdings is tab index 2 — hint via snackbar.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Open the Holdings tab to view your portfolio'),
                  ),
                );
              },
              child: const Text('View holdings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 88, child: Text(label)),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
