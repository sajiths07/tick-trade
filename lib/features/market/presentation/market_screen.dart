import 'package:material_ui/material_ui.dart';

import '../../../core/constants/stocks.dart';
import 'market_row.dart';

/// Live prices for all 10 seed stocks.
class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: kSeedSymbols.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final symbol = kSeedSymbols[index];
        return MarketRow(key: ValueKey(symbol), symbol: symbol);
      },
    );
  }
}
