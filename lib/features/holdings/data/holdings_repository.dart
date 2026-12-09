import 'holding.dart';

/// Persistence contract for portfolio holdings.
abstract class HoldingsRepository {
  Future<List<Holding>> load();
  Future<void> save(List<Holding> holdings);
}
