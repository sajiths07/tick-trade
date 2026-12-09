import 'package:decimal/decimal.dart';

/// Half-up rounding to [scale] decimal places (default 2 for money).
Decimal roundHalfUp(Decimal value, {int scale = 2}) {
  if (scale < 0) {
    throw ArgumentError.value(scale, 'scale', 'must be >= 0');
  }
  return value.round(scale: scale);
}

/// Multiply two decimals and round the product half-up to 2 places.
Decimal moneyMultiply(Decimal a, Decimal b) => roundHalfUp(a * b);

/// Multiply a money amount by an integer quantity, rounded half-up to 2 places.
Decimal moneyTimesQty(Decimal price, int qty) =>
    moneyMultiply(price, Decimal.fromInt(qty));

/// Safe division with half-up rounding to [scale] places.
Decimal moneyDivide(Decimal numerator, Decimal denominator, {int scale = 2}) {
  if (denominator == Decimal.zero) {
    throw ArgumentError('Division by zero');
  }
  final raw = (numerator / denominator).toDecimal(scaleOnInfinitePrecision: 20);
  return roundHalfUp(raw, scale: scale);
}

/// Parse a decimal from a persisted string; returns null on failure.
Decimal? tryParseDecimal(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    return Decimal.parse(raw.trim());
  } on FormatException {
    return null;
  }
}

/// Persist a [Decimal] as a plain string (no scientific notation).
String decimalToStorage(Decimal value) => value.toString();

/// Snap [price] to the nearest multiple of [tickSize] (half-up).
Decimal snapToTick(Decimal price, Decimal tickSize) {
  if (tickSize <= Decimal.zero) {
    throw ArgumentError.value(tickSize, 'tickSize', 'must be > 0');
  }
  final steps = moneyDivide(price, tickSize, scale: 0);
  return steps * tickSize;
}
