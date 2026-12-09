import 'package:decimal/decimal.dart';

import '../../shared/models/stock.dart';

/// The 10 NSE stocks used throughout TickTrade.
final List<Stock> kSeedStocks = List<Stock>.unmodifiable([
  Stock(
    symbol: 'RELIANCE',
    companyName: 'Reliance Industries',
    previousClose: Decimal.parse('2900.00'),
  ),
  Stock(
    symbol: 'TCS',
    companyName: 'Tata Consultancy Services',
    previousClose: Decimal.parse('4100.00'),
  ),
  Stock(
    symbol: 'INFY',
    companyName: 'Infosys',
    previousClose: Decimal.parse('1850.00'),
  ),
  Stock(
    symbol: 'HDFCBANK',
    companyName: 'HDFC Bank',
    previousClose: Decimal.parse('1650.00'),
  ),
  Stock(
    symbol: 'ICICIBANK',
    companyName: 'ICICI Bank',
    previousClose: Decimal.parse('1250.00'),
  ),
  Stock(
    symbol: 'SBIN',
    companyName: 'State Bank of India',
    previousClose: Decimal.parse('820.00'),
  ),
  Stock(
    symbol: 'ITC',
    companyName: 'ITC Limited',
    previousClose: Decimal.parse('470.00'),
  ),
  Stock(
    symbol: 'LT',
    companyName: 'Larsen & Toubro',
    previousClose: Decimal.parse('3600.00'),
  ),
  Stock(
    symbol: 'BHARTIARTL',
    companyName: 'Bharti Airtel',
    previousClose: Decimal.parse('1600.00'),
  ),
  Stock(
    symbol: 'AXISBANK',
    companyName: 'Axis Bank',
    previousClose: Decimal.parse('1180.00'),
  ),
]);

/// Lookup a seed stock by symbol, or null if unknown.
Stock? stockBySymbol(String symbol) {
  for (final stock in kSeedStocks) {
    if (stock.symbol == symbol) return stock;
  }
  return null;
}

/// All seed symbols in declaration order.
final List<String> kSeedSymbols = List<String>.unmodifiable(
  kSeedStocks.map((s) => s.symbol),
);
