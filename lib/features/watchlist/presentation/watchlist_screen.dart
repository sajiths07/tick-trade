import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/navigation/app_routes.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/price_cell.dart';
import '../data/watchlist.dart';
import '../providers/watchlist_providers.dart';
import 'stock_picker_sheet.dart';
import 'watchlist_dialogs.dart';

/// Manage multiple persistent watchlists with live prices.
class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLists = ref.watch(watchlistsProvider);

    return asyncLists.when(
      loading: () => const LoadingState(message: 'Loading watchlists'),
      error: (e, _) => ErrorState(
        message: e.toString(),
        onRetry: () => ref.read(watchlistsProvider.notifier).reload(),
      ),
      data: (lists) {
        if (lists.isEmpty) {
          return EmptyState(
            message: 'No watchlists yet',
            actionLabel: 'Create watchlist',
            onAction: () => showCreateWatchlistDialog(context, ref),
          );
        }

        final selectedId =
            ref.watch(selectedWatchlistIdProvider) ?? lists.first.id;
        final selected = lists.firstWhere(
          (w) => w.id == selectedId,
          orElse: () => lists.first,
        );

        return Column(
          children: [
            _WatchlistChipBar(
              lists: lists,
              selectedId: selected.id,
              onSelect: (id) =>
                  ref.read(selectedWatchlistIdProvider.notifier).state = id,
              onCreate: () => showCreateWatchlistDialog(context, ref),
              onManage: () => showManageWatchlistSheet(context, ref, selected),
            ),
            Expanded(
              child: selected.symbols.isEmpty
                  ? EmptyState(
                      message: 'This watchlist is empty',
                      icon: Icons.playlist_add,
                      actionLabel: 'Add stocks',
                      onAction: () => showStockPicker(context, ref, selected),
                    )
                  : _WatchlistBody(watchlist: selected),
            ),
          ],
        );
      },
    );
  }
}

class _WatchlistChipBar extends StatelessWidget {
  const _WatchlistChipBar({
    required this.lists,
    required this.selectedId,
    required this.onSelect,
    required this.onCreate,
    required this.onManage,
  });

  final List<Watchlist> lists;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onCreate;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: lists.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final list = lists[index];
                return ChoiceChip(
                  label: Text(list.name),
                  selected: list.id == selectedId,
                  onSelected: (_) => onSelect(list.id),
                );
              },
            ),
          ),
          IconButton(
            tooltip: 'Manage watchlist',
            onPressed: onManage,
            icon: const Icon(Icons.more_horiz),
          ),
          IconButton(
            tooltip: 'Create watchlist',
            onPressed: onCreate,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _WatchlistBody extends ConsumerWidget {
  const _WatchlistBody({required this.watchlist});

  final Watchlist watchlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => showStockPicker(context, ref, watchlist),
              icon: const Icon(Icons.add),
              label: const Text('Add stocks'),
            ),
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: watchlist.symbols.length,
            onReorderItem: (oldIndex, newIndex) {
              ref
                  .read(watchlistsProvider.notifier)
                  .reorder(watchlist.id, oldIndex, newIndex);
            },
            itemBuilder: (context, index) {
              final symbol = watchlist.symbols[index];
              return _WatchlistRow(
                key: ValueKey(symbol),
                symbol: symbol,
                index: index,
                watchlistId: watchlist.id,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WatchlistRow extends ConsumerWidget {
  const _WatchlistRow({
    super.key,
    required this.symbol,
    required this.index,
    required this.watchlistId,
  });

  final String symbol;
  final int index;
  final String watchlistId;

  Future<void> _removeWithConfirm(BuildContext context) async {
    final confirmed = await confirmRemoveStock(context, symbol: symbol);
    if (!confirmed || !context.mounted) return;
    await _removeAndOfferUndo(context);
  }

  Future<void> _removeAndOfferUndo(BuildContext context) async {
    // Capture container BEFORE the row is disposed by the list update.
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);

    await container
        .read(watchlistsProvider.notifier)
        .removeSymbol(watchlistId, symbol);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed $symbol'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            container.read(watchlistsProvider.notifier).addSymbols(
              watchlistId,
              [symbol],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Capture before dismissible/remove disposes this row (Undo must not use ref).
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);

    return RepaintBoundary(
      child: Dismissible(
        key: ValueKey('dismiss-$symbol'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => confirmRemoveStock(context, symbol: symbol),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          color: Theme.of(context).colorScheme.errorContainer,
          child: const Icon(Icons.delete_outline),
        ),
        onDismissed: (_) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await container
                .read(watchlistsProvider.notifier)
                .removeSymbol(watchlistId, symbol);
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(
                content: Text('Removed $symbol'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () {
                    container.read(watchlistsProvider.notifier).addSymbols(
                      watchlistId,
                      [symbol],
                    );
                  },
                ),
              ),
            );
          });
        },
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => openTicket(context, symbol: symbol),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
                Expanded(child: PriceCell(symbol: symbol, compact: true)),
                IconButton(
                  tooltip: 'Remove $symbol',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => _removeWithConfirm(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
