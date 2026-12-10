import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/stocks.dart';
import '../../core/theme/price_colors.dart';
import '../../core/utils/money_format.dart';
import '../../services/market_feed/quote_providers.dart';
import '../models/enums.dart';
import 'stock_avatar.dart';

/// TradingView-style quote row: avatar + symbol | price + change under it.
///
/// Day-change (vs previous close) drives text color / arrows.
/// Each new tick flashes a brief green (up) or red (down) background
/// based on [Quote.lastDirection], as required by the live-prices feature.
class PriceCell extends ConsumerStatefulWidget {
  const PriceCell({
    super.key,
    required this.symbol,
    this.compact = false,
    this.showCompanyName = true,
    this.showAvatar = true,
  });

  final String symbol;
  final bool compact;
  final bool showCompanyName;
  final bool showAvatar;

  @override
  ConsumerState<PriceCell> createState() => _PriceCellState();
}

class _PriceCellState extends ConsumerState<PriceCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash;
  Animation<Color?> _bg = const AlwaysStoppedAnimation<Color?>(null);
  int? _lastSequence;

  @override
  void initState() {
    super.initState();
    _flash = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  void _triggerFlash(PriceDirection direction) {
    if (direction == PriceDirection.none) return;
    final flashColor = direction == PriceDirection.up
        ? PriceColors.up.withValues(alpha: 0.22)
        : PriceColors.down.withValues(alpha: 0.22);
    _bg = ColorTween(begin: flashColor, end: Colors.transparent).animate(
      CurvedAnimation(parent: _flash, curve: Curves.easeOut),
    );
    _flash.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(quoteProvider(widget.symbol), (prev, next) {
      final sequence = next?.sequence;
      final direction = next?.lastDirection ?? PriceDirection.none;
      if (sequence == null || sequence == _lastSequence) return;
      _lastSequence = sequence;
      _triggerFlash(direction);
    });

    final ltp = ref.watch(
      quoteProvider(widget.symbol).select((q) => q?.ltp),
    );
    final change = ref.watch(
      quoteProvider(widget.symbol).select((q) => q?.change),
    );
    final changePct = ref.watch(
      quoteProvider(widget.symbol).select((q) => q?.changePercent),
    );
    final company =
        stockBySymbol(widget.symbol)?.companyName ?? widget.symbol;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final avatarSize = widget.compact ? 34.0 : 40.0;

    if (ltp == null || change == null || changePct == null) {
      return SizedBox(
        height: widget.compact ? 60 : 68,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 8 : 16,
          ),
          child: Row(
            children: [
              if (widget.showAvatar) ...[
                StockAvatar(symbol: widget.symbol, size: avatarSize),
                const SizedBox(width: 12),
              ],
              Text(
                widget.symbol,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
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
          '${widget.symbol} last price ${formatLtp(ltp)}, '
          'change ${formatInrSigned(change)} (${formatPercent(changePct)})',
      child: AnimatedBuilder(
        animation: _flash,
        builder: (context, child) {
          return ColoredBox(
            color: _bg.value ?? Colors.transparent,
            child: child,
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 8 : 16,
            vertical: widget.compact ? 10 : 12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.showAvatar) ...[
                StockAvatar(symbol: widget.symbol, size: avatarSize),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    if (widget.showCompanyName) ...[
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
              const SizedBox(width: 12),
              // TradingView: price + change% stacked on the right (one column).
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatLtp(ltp),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: widget.compact ? 15 : 16,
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
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
