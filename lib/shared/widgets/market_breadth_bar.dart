import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/price_colors.dart';
import '../../services/market_feed/quote_providers.dart';

/// Live feed pulse + advancers / decliners / unchanged counts.
class MarketBreadthBar extends ConsumerWidget {
  const MarketBreadthBar({super.key, this.symbols});

  /// When null, uses every symbol in the quote map.
  final List<String>? symbols;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotes = ref.watch(quotesMapProvider);
    final iterable = symbols == null
        ? quotes.values
        : [
            for (final s in symbols!)
              if (quotes[s] != null) quotes[s]!,
          ];

    var up = 0;
    var down = 0;
    var flat = 0;
    for (final q in iterable) {
      if (q.change > Decimal.zero) {
        up++;
      } else if (q.change < Decimal.zero) {
        down++;
      } else {
        flat++;
      }
    }

    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final tps = ref.watch(measuredTicksPerSecProvider).valueOrNull ?? 0;

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
        alpha: 0.55,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: PriceColors.up,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'LIVE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: PriceColors.up,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '· $tps t/s',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: muted,
              ),
            ),
            const Spacer(),
            _Count(label: '↑ $up', color: PriceColors.up),
            const SizedBox(width: 12),
            _Count(label: '↓ $down', color: PriceColors.down),
            if (flat > 0) ...[
              const SizedBox(width: 12),
              _Count(label: '• $flat', color: PriceColors.flat),
            ],
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
