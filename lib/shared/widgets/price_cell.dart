import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/stocks.dart';
import '../../core/theme/price_colors.dart';
import '../../core/utils/money_format.dart';
import '../../services/market_feed/quote_providers.dart';

/// Dense Upstox-style quote row: symbol + company | change | LTP.
///
/// Colors follow day change vs previous close (not last-tick flash).
/// No full-row background highlight.
class PriceCell extends ConsumerWidget {
  const PriceCell({
    super.key,
    required this.symbol,
    this.compact = false,
    this.showCompanyName = true,
  });

  final String symbol;
  final bool compact;
  final bool showCompanyName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ltp = ref.watch(quoteProvider(symbol).select((q) => q?.ltp));
    final change = ref.watch(quoteProvider(symbol).select((q) => q?.change));
    final changePct = ref.watch(
      quoteProvider(symbol).select((q) => q?.changePercent),
    );
    final company = stockBySymbol(symbol)?.companyName ?? symbol;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    if (ltp == null || change == null || changePct == null) {
      return SizedBox(
        height: compact ? 56 : 64,
        child: const Align(
          alignment: Alignment.centerLeft,
          child: Text('—'),
        ),
      );
    }

    final color = change > Decimal.zero
        ? PriceColors.up
        : change < Decimal.zero
        ? PriceColors.down
        : PriceColors.flat;
    final arrow = change > Decimal.zero
        ? '▲'
        : change < Decimal.zero
        ? '▼'
        : '•';

    return Semantics(
      label:
          '$symbol last price ${formatLtp(ltp)}, '
          'change ${formatInrSigned(change)} (${formatPercent(changePct)})',
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 16,
          vertical: compact ? 10 : 14,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    symbol,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  if (showCompanyName) ...[
                    const SizedBox(height: 3),
                    Text(
                      company,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: muted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatLtp(ltp),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$arrow ${formatInrSigned(change)}  ${formatPercent(changePct)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w500,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
