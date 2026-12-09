import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/price_colors.dart';
import '../../../core/utils/money_format.dart';
import '../../../services/market_feed/quote_providers.dart';
import '../../../shared/navigation/app_routes.dart';
import '../data/holding.dart';
import '../domain/pnl_calculator.dart';

/// One holdings row; listens only to its own symbol quote for live P&L.
class HoldingRow extends ConsumerWidget {
  const HoldingRow({super.key, required this.holding});

  final Holding holding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ltp = ref.watch(
      quoteProvider(holding.symbol).select((q) => q?.ltp),
    );
    const calc = PnlCalculator();
    final pnl = calc.row(holding, ltp ?? holding.avgCost);
    final color = pnl.pnl > Decimal.zero
        ? PriceColors.up
        : pnl.pnl < Decimal.zero
        ? PriceColors.down
        : PriceColors.flat;
    final arrow = pnl.pnl > Decimal.zero
        ? '▲'
        : pnl.pnl < Decimal.zero
        ? '▼'
        : '•';

    return RepaintBoundary(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => openTicket(context, symbol: holding.symbol),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        holding.symbol,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      formatInr(pnl.currentValue),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Qty ${holding.quantity} · Avg ${formatInr(holding.avgCost)} · '
                  'LTP ${formatInr(pnl.ltp)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '$arrow ${formatInrSigned(pnl.pnl)} (${formatPercent(pnl.pnlPercent)})',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
