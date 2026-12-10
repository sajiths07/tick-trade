import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/stocks.dart';
import '../../../core/theme/price_colors.dart';
import '../../../core/utils/money_format.dart';
import '../../../services/market_feed/quote_providers.dart';
import '../data/watchlist.dart';
import '../providers/watchlist_providers.dart';

/// Multi-select stock picker for adding symbols to a watchlist.
Future<void> showStockPicker(
  BuildContext context,
  WidgetRef ref,
  Watchlist watchlist,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _StockPickerSheet(watchlist: watchlist),
  );
}

class _StockPickerSheet extends ConsumerStatefulWidget {
  const _StockPickerSheet({required this.watchlist});

  final Watchlist watchlist;

  @override
  ConsumerState<_StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends ConsumerState<_StockPickerSheet> {
  late final Set<String> _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = {};
  }

  @override
  Widget build(BuildContext context) {
    final already = widget.watchlist.symbols.toSet();
    final filtered = kSeedStocks.where((s) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return s.symbol.toLowerCase().contains(q) ||
          s.companyName.toLowerCase().contains(q);
    }).toList(growable: false);

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add stocks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  FilledButton(
                    onPressed: _selected.isEmpty
                        ? null
                        : () async {
                            await ref
                                .read(watchlistsProvider.notifier)
                                .addSymbols(widget.watchlist.id, _selected);
                            if (context.mounted) Navigator.pop(context);
                          },
                    child: Text('Add (${_selected.length})'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search symbol or company',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final stock = filtered[index];
                  final isAdded = already.contains(stock.symbol);
                  final isSelected = _selected.contains(stock.symbol);
                  final quote = ref.watch(quoteProvider(stock.symbol));
                  final change = quote?.change;
                  final pctColor = change == null
                      ? PriceColors.flat
                      : change > Decimal.zero
                      ? PriceColors.up
                      : change < Decimal.zero
                      ? PriceColors.down
                      : PriceColors.flat;

                  return CheckboxListTile(
                    value: isAdded ? true : isSelected,
                    enabled: !isAdded,
                    title: Text(
                      stock.symbol,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(stock.companyName),
                    secondary: SizedBox(
                      width: 96,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            quote == null ? '—' : formatLtp(quote.ltp),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (quote != null)
                            Text(
                              formatPercent(quote.changePercent),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: pctColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          if (isAdded)
                            Text(
                              'Added',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                        ],
                      ),
                    ),
                    onChanged: isAdded
                        ? null
                        : (checked) {
                            setState(() {
                              if (checked ?? false) {
                                _selected.add(stock.symbol);
                              } else {
                                _selected.remove(stock.symbol);
                              }
                            });
                          },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
