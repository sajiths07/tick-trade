import 'package:decimal/decimal.dart';

import '../../../core/errors/failures.dart';
import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/money_format.dart';
import '../../../shared/models/enums.dart';

/// Pure order form validation (no Flutter imports).
class OrderValidators {
  const OrderValidators();

  /// Parses quantity text; throws [ValidationFailure] on bad input.
  int parseQuantity(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Enter a quantity');
    }
    if (trimmed.contains('.') || trimmed.contains(',')) {
      throw const ValidationFailure('Quantity must be a whole number');
    }
    final qty = int.tryParse(trimmed);
    if (qty == null) {
      throw const ValidationFailure('Quantity must be a whole number');
    }
    if (qty <= 0) {
      throw const ValidationFailure('Quantity must be greater than zero');
    }
    return qty;
  }

  /// Returns a user-facing error message, or null when valid.
  String? validate({
    required String quantityText,
    required OrderSide side,
    required Decimal ltp,
    required Decimal walletBalance,
    required int heldQuantity,
  }) {
    try {
      final qty = parseQuantity(quantityText);
      final value = moneyTimesQty(ltp, qty);
      if (side == OrderSide.buy) {
        if (value > walletBalance) {
          return 'Insufficient balance. Need ${formatInr(value)}, '
              'available ${formatInr(walletBalance)}';
        }
      } else {
        if (heldQuantity <= 0) {
          return 'You do not hold any shares of this stock';
        }
        if (qty > heldQuantity) {
          return 'You hold only $heldQuantity shares';
        }
      }
      return null;
    } on ValidationFailure catch (e) {
      return e.message;
    }
  }
}
