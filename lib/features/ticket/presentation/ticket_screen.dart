import 'package:material_ui/material_ui.dart';

import '../../../shared/models/enums.dart';

/// Buy/Sell ticket placeholder — filled in the ticket feature phase.
class TicketScreen extends StatelessWidget {
  const TicketScreen({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  final String symbol;
  final OrderSide initialSide;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$symbol · ${initialSide.name.toUpperCase()}'),
      ),
      body: const Center(child: Text('Ticket coming soon')),
    );
  }
}
