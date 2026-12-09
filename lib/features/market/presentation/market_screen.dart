import 'package:material_ui/material_ui.dart';

import '../../../core/constants/stocks.dart';
import 'market_row.dart';

/// Live prices for all 10 seed stocks — dense trading-board layout.
class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  'SYMBOL',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  'LTP / CHANGE',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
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
            itemCount: kSeedSymbols.length,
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
              final symbol = kSeedSymbols[index];
              return MarketRow(key: ValueKey(symbol), symbol: symbol);
            },
          ),
        ),
      ],
    );
  }
}
