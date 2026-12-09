/// Base typed failure for TickTrade domain/data layers.
sealed class AppFailure implements Exception {
  const AppFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

final class InsufficientBalance extends AppFailure {
  const InsufficientBalance({
    required this.needed,
    required this.available,
  }) : super('Insufficient balance. Need $needed, available $available');

  final String needed;
  final String available;
}

final class InsufficientHoldings extends AppFailure {
  const InsufficientHoldings({
    required this.held,
    required this.requested,
  }) : super('You hold only $held shares');

  final int held;
  final int requested;
}

final class NoHoldings extends AppFailure {
  const NoHoldings(String symbol)
    : super('You do not hold any shares of $symbol');
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

final class StorageFailure extends AppFailure {
  const StorageFailure([super.message = 'Failed to read or write local data']);
}

final class UnknownStockFailure extends AppFailure {
  const UnknownStockFailure(String symbol)
    : super('Unknown stock symbol: $symbol');
}

final class OrderInProgressFailure extends AppFailure {
  const OrderInProgressFailure()
    : super('An order is already being processed');
}
