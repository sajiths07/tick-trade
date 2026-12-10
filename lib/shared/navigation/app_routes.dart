import 'package:material_ui/material_ui.dart';

import '../../features/chart/presentation/chart_screen.dart';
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
      builder: (_) => TicketScreen(symbol: symbol, initialSide: initialSide),
    ),
  );
}

/// Opens the simulated candlestick chart for [symbol].
Future<void> openChart(
  BuildContext context, {
  required String symbol,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChartScreen(symbol: symbol),
    ),
  );
}
