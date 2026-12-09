import 'pnl_calculator.dart';

enum HoldingsSortField { pnl, symbol, currentValue }

/// Pure sort for holdings rows.
class HoldingsSorter {
  const HoldingsSorter();

  List<HoldingPnl> sort(
    List<HoldingPnl> rows, {
    required HoldingsSortField field,
    required bool ascending,
  }) {
    final copy = List<HoldingPnl>.from(rows);
    copy.sort((a, b) {
      final cmp = switch (field) {
        HoldingsSortField.pnl => a.pnl.compareTo(b.pnl),
        HoldingsSortField.symbol => a.symbol.compareTo(b.symbol),
        HoldingsSortField.currentValue => a.currentValue.compareTo(
          b.currentValue,
        ),
      };
      return ascending ? cmp : -cmp;
    });
    return copy;
  }
}
