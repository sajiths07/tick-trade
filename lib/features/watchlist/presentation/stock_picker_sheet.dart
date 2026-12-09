import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/stocks.dart';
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

  @override
  void initState() {
    super.initState();
    _selected = {};
  }

  @override
  Widget build(BuildContext context) {
    final already = widget.watchlist.symbols.toSet();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: kSeedStocks.length,
                itemBuilder: (context, index) {
                  final stock = kSeedStocks[index];
                  final isAdded = already.contains(stock.symbol);
                  final isSelected = _selected.contains(stock.symbol);
                  return CheckboxListTile(
                    value: isAdded ? true : isSelected,
                    enabled: !isAdded,
                    title: Text(stock.symbol),
                    subtitle: Text(stock.companyName),
                    secondary: isAdded
                        ? const Text('Added')
                        : null,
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
