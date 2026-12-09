import 'package:decimal/decimal.dart';

import '../../../core/utils/decimal_utils.dart';

/// Weighted average cost: (oldQty×oldAvg + qty×price) / (oldQty+qty), 2dp half-up.
Decimal weightedAverageCost({
  required int oldQty,
  required Decimal oldAvg,
  required int buyQty,
  required Decimal buyPrice,
}) {
  if (buyQty <= 0) {
    throw ArgumentError.value(buyQty, 'buyQty', 'must be positive');
  }
  if (oldQty < 0) {
    throw ArgumentError.value(oldQty, 'oldQty', 'must be >= 0');
  }
  final oldValue = moneyTimesQty(oldAvg, oldQty);
  final buyValue = moneyTimesQty(buyPrice, buyQty);
  final totalQty = oldQty + buyQty;
  return moneyDivide(oldValue + buyValue, Decimal.fromInt(totalQty));
}
