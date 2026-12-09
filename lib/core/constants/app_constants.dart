import 'package:decimal/decimal.dart';

/// Starting wallet balance: ₹10,00,000.00
final Decimal kStartingWalletBalance = Decimal.parse('1000000.00');

/// Default watchlist name seeded on first launch.
const String kDefaultWatchlistName = 'My Watchlist';

/// Max length for a watchlist name.
const int kWatchlistNameMaxLength = 32;

/// Tick size used by the mock feed (₹0.05).
final Decimal kTickSize = Decimal.parse('0.05');

/// Soft floor multiplier relative to previousClose (prices never go below this).
final Decimal kPriceFloorRatio = Decimal.parse('0.5');
