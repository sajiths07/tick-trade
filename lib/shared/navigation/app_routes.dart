import 'package:material_ui/material_ui.dart';

import '../../features/ticket/presentation/ticket_screen.dart';
import '../models/enums.dart';

/// Shared navigation helpers so feature UIs do not import each other.
Future<void> openTicket(
  BuildContext context, {
  required String symbol,
  OrderSide initialSide = OrderSide.buy,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => TicketScreen(
        symbol: symbol,
        initialSide: initialSide,
      ),
    ),
  );
}
