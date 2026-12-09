import 'package:material_ui/material_ui.dart';

import '../../../shared/navigation/app_routes.dart';
import '../../../shared/widgets/price_cell.dart';

/// Single market list row with stable [ValueKey] on the symbol.
class MarketRow extends StatelessWidget {
  const MarketRow({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => openTicket(context, symbol: symbol),
          splashColor: Theme.of(context).colorScheme.primary.withValues(
            alpha: 0.08,
          ),
          highlightColor: Theme.of(context).colorScheme.primary.withValues(
            alpha: 0.04,
          ),
          child: PriceCell(symbol: symbol),
        ),
      ),
    );
  }
}
