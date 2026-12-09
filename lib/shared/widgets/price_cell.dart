import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/price_colors.dart';
import '../../core/utils/money_format.dart';
import '../../services/market_feed/quote_providers.dart';
import '../models/enums.dart';

/// Dense LTP + change cell that flashes green/red on its own symbol's ticks.
class PriceCell extends ConsumerStatefulWidget {
  const PriceCell({
    super.key,
    required this.symbol,
    this.compact = false,
  });

  final String symbol;
  final bool compact;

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
      duration: const Duration(milliseconds: 400),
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
        ? PriceColors.up.withValues(alpha: 0.28)
        : PriceColors.down.withValues(alpha: 0.28);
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
    final direction = ref.watch(
      quoteProvider(widget.symbol).select((q) => q?.lastDirection),
    );

    final color = switch (direction) {
      PriceDirection.up => PriceColors.up,
      PriceDirection.down => PriceColors.down,
      _ => PriceColors.flat,
    };
    final arrow = switch (direction) {
      PriceDirection.up => '▲',
      PriceDirection.down => '▼',
      _ => '•',
    };

    if (ltp == null || change == null || changePct == null) {
      return const SizedBox(height: 40, child: Text('—'));
    }

    final changeText =
        '$arrow ${formatInrSigned(change)} (${formatPercent(changePct)})';

    return Semantics(
      label:
          '${widget.symbol} last price ${formatLtp(ltp)}, change $changeText',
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
            horizontal: widget.compact ? 4 : 8,
            vertical: 8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.symbol,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      changeText,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatLtp(ltp),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
