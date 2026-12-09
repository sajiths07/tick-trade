import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// A tradeable instrument with a fixed previous close used for day change.
class Stock extends Equatable {
  const Stock({
    required this.symbol,
    required this.companyName,
    required this.previousClose,
  });

  final String symbol;
  final String companyName;
  final Decimal previousClose;

  @override
  List<Object?> get props => [symbol, companyName, previousClose];
}
