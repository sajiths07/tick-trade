import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/holdings_sorter.dart';
import '../providers/holdings_providers.dart';

/// Sort field + direction control for the holdings list.
class HoldingsSortControl extends ConsumerWidget {
  const HoldingsSortControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final field = ref.watch(holdingsSortFieldProvider);
    final ascending = ref.watch(holdingsSortAscendingProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: SegmentedButton<HoldingsSortField>(
              segments: const [
                ButtonSegment(
                  value: HoldingsSortField.pnl,
                  label: Text('P&L'),
                ),
                ButtonSegment(
                  value: HoldingsSortField.symbol,
                  label: Text('Symbol'),
                ),
                ButtonSegment(
                  value: HoldingsSortField.currentValue,
                  label: Text('Value'),
                ),
              ],
              selected: {field},
              onSelectionChanged: (s) {
                ref.read(holdingsSortFieldProvider.notifier).state = s.first;
              },
            ),
          ),
          IconButton(
            tooltip: ascending ? 'Ascending' : 'Descending',
            onPressed: () {
              ref.read(holdingsSortAscendingProvider.notifier).state =
                  !ascending;
            },
            icon: Icon(ascending ? Icons.arrow_upward : Icons.arrow_downward),
          ),
        ],
      ),
    );
  }
}
