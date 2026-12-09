import 'watchlist.dart';

/// Persistence contract for watchlists (swappable storage backends).
abstract class WatchlistRepository {
  Future<List<Watchlist>> load();
  Future<void> save(List<Watchlist> watchlists);
}
