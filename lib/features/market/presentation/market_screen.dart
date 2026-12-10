import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/models/quote_sort.dart';
import '../../../shared/widgets/market_breadth_bar.dart';
import '../../../shared/widgets/quote_board_header.dart';
import '../providers/market_providers.dart';
import 'market_row.dart';

/// Live prices for all seed stocks — dense trading-board layout.
class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbols = ref.watch(marketSortedSymbolsProvider);
    final field = ref.watch(marketSortFieldProvider);
    final ascending = ref.watch(marketSortAscendingProvider);

    return Column(
      children: [
        const MarketBreadthBar(),
        QuoteBoardHeader(
          // Align with avatar + symbol column in PriceCell.
          leading: const SizedBox(width: 52),
          activeField: field,
          ascending: ascending,
          onSymbolTap: () => toggleMarketSort(ref, QuoteSortField.symbol),
          onPriceTap: () => toggleMarketSort(ref, QuoteSortField.ltp),
          onChangeTap: () =>
              toggleMarketSort(ref, QuoteSortField.changePercent),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).colorScheme.outlineVariant.withValues(
            alpha: 0.35,
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: symbols.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              endIndent: 16,
              color: Theme.of(context).colorScheme.outlineVariant.withValues(
                alpha: 0.25,
              ),
            ),
            itemBuilder: (context, index) {
              final symbol = symbols[index];
              return MarketRow(key: ValueKey(symbol), symbol: symbol);
            },
          ),
        ),
      ],
    );
  }
}
