import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/navigation/app_routes.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/market_breadth_bar.dart';
import '../../../shared/widgets/price_cell.dart';
import '../../../shared/widgets/quote_board_header.dart';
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
            // Dedicated full-width row for watchlist names only.
            _WatchlistNameRow(
              lists: lists,
              selectedId: selected.id,
              onSelect: (id) =>
                  ref.read(selectedWatchlistIdProvider.notifier).state = id,
            ),
            // Separate actions row: count + Add stocks + manage.
            _WatchlistActionsRow(
              selected: selected,
              onCreate: () => showCreateWatchlistDialog(context, ref),
              onManage: () => showManageWatchlistSheet(context, ref, selected),
              onAddStocks: () => showStockPicker(context, ref, selected),
            ),
            if (selected.symbols.isNotEmpty)
              MarketBreadthBar(symbols: selected.symbols),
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

/// Watchlist names on their own row — no action icons mixed in.
class _WatchlistNameRow extends StatelessWidget {
  const _WatchlistNameRow({
    required this.lists,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Watchlist> lists;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          itemCount: lists.length,
          separatorBuilder: (context, index) => const SizedBox(width: 4),
          itemBuilder: (context, index) {
            final list = lists[index];
            final selected = list.id == selectedId;
            return InkWell(
              onTap: () => onSelect(list.id),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? scheme.primary : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                child: Text(
                  list.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Add / manage controls on a separate row under the names.
class _WatchlistActionsRow extends StatelessWidget {
  const _WatchlistActionsRow({
    required this.selected,
    required this.onCreate,
    required this.onManage,
    required this.onAddStocks,
  });

  final Watchlist selected;
  final VoidCallback onCreate;
  final VoidCallback onManage;
  final VoidCallback onAddStocks;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final count = selected.symbols.length;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count ${count == 1 ? 'stock' : 'stocks'} · swipe to remove',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: onAddStocks,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add stocks'),
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'New watchlist',
              onPressed: onCreate,
              icon: const Icon(Icons.playlist_add),
            ),
            IconButton(
              tooltip: 'Rename or delete',
              onPressed: onManage,
              icon: const Icon(Icons.more_vert),
            ),
          ],
        ),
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
        const QuoteBoardHeader(
          leading: SizedBox(width: 24),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).colorScheme.outlineVariant.withValues(
            alpha: 0.35,
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: watchlist.symbols.length,
            proxyDecorator: (child, index, animation) {
              return Material(
                elevation: 2,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: child,
              );
            },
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return RepaintBoundary(
      child: Dismissible(
        key: ValueKey('dismiss-$symbol'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => confirmRemoveStock(context, symbol: symbol),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: Theme.of(context).colorScheme.errorContainer,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Remove',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ],
          ),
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
            splashColor: Theme.of(context).colorScheme.primary.withValues(
              alpha: 0.08,
            ),
            highlightColor: Theme.of(context).colorScheme.primary.withValues(
              alpha: 0.04,
            ),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: SizedBox(
                      width: 28,
                      child: Icon(
                        Icons.drag_indicator,
                        size: 18,
                        color: muted.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PriceCell(symbol: symbol, compact: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
