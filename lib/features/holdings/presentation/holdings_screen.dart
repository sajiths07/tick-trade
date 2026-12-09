import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../providers/holdings_providers.dart';
import '../providers/holdings_view_providers.dart';
import 'holding_row.dart';
import 'holdings_sort_control.dart';
import 'holdings_summary_card.dart';

/// Portfolio list with live P&L, sorting, and aggregate summary.
class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncHoldings = ref.watch(holdingsProvider);

    return asyncHoldings.when(
      loading: () => const LoadingState(message: 'Loading holdings'),
      error: (e, _) => ErrorState(
        message: e.toString(),
        onRetry: () => ref.read(holdingsProvider.notifier).reload(),
      ),
      data: (holdings) {
        if (holdings.isEmpty) {
          return EmptyState(
            message: 'No holdings yet. Buy from the Market tab.',
            icon: Icons.account_balance_wallet_outlined,
            actionLabel: 'Go to Market',
            onAction: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Switch to the Market tab to place a buy order'),
                ),
              );
            },
          );
        }

        final ordered = ref.watch(holdingsSortedSymbolsProvider);
        final bySymbol = {for (final h in holdings) h.symbol: h};

        return Column(
          children: [
            const HoldingsSummaryCard(),
            const HoldingsSortControl(),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: ordered.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final symbol = ordered[index];
                  final holding = bySymbol[symbol];
                  if (holding == null) return const SizedBox.shrink();
                  return HoldingRow(
                    key: ValueKey(symbol),
                    holding: holding,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
