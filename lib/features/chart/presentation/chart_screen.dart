import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/stocks.dart';
import '../../../core/theme/price_colors.dart';
import '../../../core/utils/money_format.dart';
import '../../../services/market_feed/quote_providers.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/quote.dart';
import '../../../shared/navigation/app_routes.dart';
import '../../../shared/widgets/stock_avatar.dart';
import '../domain/candle.dart';
import '../domain/candle_generator.dart';
import 'candle_chart.dart';

/// Simulated TradingView-style chart for one symbol.
///
/// Historical candles are fixed; only the current forming candle tracks LTP.
class ChartScreen extends ConsumerStatefulWidget {
  const ChartScreen({super.key, required this.symbol});

  final String symbol;

  @override
  ConsumerState<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends ConsumerState<ChartScreen> {
  ChartInterval _interval = ChartInterval.m15;
  LiveCandleSeries? _series;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapIfNeeded());
  }

  void _bootstrapIfNeeded() {
    final quote = ref.read(quoteProvider(widget.symbol));
    final ltp = quote?.ltp;
    if (ltp == null || !mounted) return;
    final prev =
        quote?.previousClose ??
        stockBySymbol(widget.symbol)?.previousClose ??
        Decimal.one;
    if (_series != null &&
        _series!.symbol == widget.symbol &&
        _series!.interval == _interval) {
      return;
    }
    setState(() {
      _series = LiveCandleSeries.bootstrap(
        symbol: widget.symbol,
        previousClose: prev,
        ltp: ltp,
        interval: _interval,
      );
    });
  }

  void _onQuote(Quote? quote) {
    final ltp = quote?.ltp;
    if (ltp == null) return;
    final prev =
        quote?.previousClose ??
        stockBySymbol(widget.symbol)?.previousClose ??
        Decimal.one;

    setState(() {
      final series = _series;
      if (series == null ||
          series.symbol != widget.symbol ||
          series.interval != _interval) {
        _series = LiveCandleSeries.bootstrap(
          symbol: widget.symbol,
          previousClose: prev,
          ltp: ltp,
          interval: _interval,
        );
      } else {
        series.applyTick(ltp);
      }
    });
  }

  void _setInterval(ChartInterval interval) {
    if (_interval == interval) return;
    final quote = ref.read(quoteProvider(widget.symbol));
    final ltp = quote?.ltp;
    final prev =
        quote?.previousClose ??
        stockBySymbol(widget.symbol)?.previousClose ??
        Decimal.one;
    setState(() {
      _interval = interval;
      if (ltp != null) {
        _series = LiveCandleSeries.bootstrap(
          symbol: widget.symbol,
          previousClose: prev,
          ltp: ltp,
          interval: interval,
        );
      } else {
        _series = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Quote?>(quoteProvider(widget.symbol), (prev, next) {
      // Skip duplicate sequence-less nulls; apply every LTP change to live candle.
      if (next?.ltp == null) return;
      if (prev?.ltp == next!.ltp &&
          prev?.sequence == next.sequence &&
          _series != null) {
        return;
      }
      _onQuote(next);
    });

    final quote = ref.watch(quoteProvider(widget.symbol));
    final stock = stockBySymbol(widget.symbol);
    final ltp = quote?.ltp;
    final change = quote?.change;
    final changePct = quote?.changePercent;

    final candles = _series?.candles ?? const <Candle>[];
    final last = candles.isEmpty ? null : candles.last;

    final color = change == null
        ? PriceColors.flat
        : change > Decimal.zero
        ? PriceColors.up
        : change < Decimal.zero
        ? PriceColors.down
        : PriceColors.flat;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            StockAvatar(symbol: widget.symbol, size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.symbol,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    stock?.companyName ?? widget.symbol,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  ltp == null ? '—' : formatLtp(ltp),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                if (change != null && changePct != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${formatInrSigned(change)}  ${formatPercent(changePct)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (last != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  _Ohlc('O', last.open),
                  _Ohlc('H', last.high),
                  _Ohlc('L', last.low),
                  _Ohlc('C', last.close),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final interval in ChartInterval.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(interval.label),
                      selected: _interval == interval,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => _setInterval(interval),
                    ),
                  ),
                const Spacer(),
                Text(
                  'Live candle',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: candles.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : CandleChart(candles: candles),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => openTicket(
                        context,
                        symbol: widget.symbol,
                        initialSide: OrderSide.buy,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: PriceColors.up,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Buy'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => openTicket(
                        context,
                        symbol: widget.symbol,
                        initialSide: OrderSide.sell,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: PriceColors.down,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Sell'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ohlc extends StatelessWidget {
  const _Ohlc(this.label, this.value);

  final String label;
  final Decimal value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            TextSpan(
              text: formatLtp(value),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
