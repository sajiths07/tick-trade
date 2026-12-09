import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

import 'decimal_utils.dart';

final NumberFormat _inrFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

final NumberFormat _pctFormat = NumberFormat('+0.00;-0.00', 'en_IN');

final NumberFormat _signedInrFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

/// Format money with Indian grouping and the ₹ symbol, e.g. ₹1,23,456.75.
String formatInr(Decimal amount) {
  final rounded = roundHalfUp(amount);
  return _inrFormat.format(rounded.toDouble());
}

/// Format a signed INR amount with an explicit + for gains.
String formatInrSigned(Decimal amount) {
  final rounded = roundHalfUp(amount);
  final formatted = _signedInrFormat.format(rounded.toDouble());
  if (rounded > Decimal.zero && !formatted.startsWith('+')) {
    return '+$formatted';
  }
  return formatted;
}

/// Format a percentage already expressed as a percent value (e.g. 1.25 → +1.25%).
String formatPercent(Decimal percent) {
  final rounded = roundHalfUp(percent);
  return '${_pctFormat.format(rounded.toDouble())}%';
}

/// Format a raw Decimal LTP without forcing a sign.
String formatLtp(Decimal ltp) => formatInr(ltp);
