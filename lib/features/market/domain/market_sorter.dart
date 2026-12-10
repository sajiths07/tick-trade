import '../../../shared/models/quote.dart';
import '../../../shared/models/quote_sort.dart';

/// Pure sort for market quote rows.
class MarketSorter {
  const MarketSorter();

  List<Quote> sort(
    List<Quote> quotes, {
    required QuoteSortField field,
    required bool ascending,
  }) {
    final copy = List<Quote>.from(quotes);
    copy.sort((a, b) {
      final cmp = switch (field) {
        QuoteSortField.symbol => a.symbol.compareTo(b.symbol),
        QuoteSortField.ltp => a.ltp.compareTo(b.ltp),
        QuoteSortField.changePercent =>
          a.changePercent.compareTo(b.changePercent),
      };
      return ascending ? cmp : -cmp;
    });
    return copy;
  }
}
