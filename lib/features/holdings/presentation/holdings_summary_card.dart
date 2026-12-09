import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/price_colors.dart';
import '../../../core/utils/money_format.dart';
import '../providers/holdings_view_providers.dart';

/// Pinned aggregate portfolio summary (same snapshot as rows).
class HoldingsSummaryCard extends ConsumerWidget {
  const HoldingsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(holdingsSummaryProvider);
    final pnlColor = summary.totalPnl > Decimal.zero
        ? PriceColors.up
        : summary.totalPnl < Decimal.zero
        ? PriceColors.down
        : PriceColors.flat;

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Portfolio',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _line('Invested', formatInr(summary.totalInvested)),
            _line('Current', formatInr(summary.currentValue)),
            _line(
              'P&L',
              '${formatInrSigned(summary.totalPnl)} '
              '(${formatPercent(summary.totalPnlPercent)})',
              valueColor: pnlColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
