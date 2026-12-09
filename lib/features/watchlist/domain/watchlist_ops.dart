import '../data/watchlist.dart';

/// Pure helpers for mutating watchlist collections (no Flutter imports).
class WatchlistOps {
  const WatchlistOps();

  Watchlist addSymbols(Watchlist list, Iterable<String> symbols) {
    final next = List<String>.from(list.symbols);
    for (final s in symbols) {
      if (!next.contains(s)) next.add(s);
    }
    return list.copyWith(symbols: next);
  }

  Watchlist removeSymbol(Watchlist list, String symbol) {
    return list.copyWith(
      symbols: list.symbols.where((s) => s != symbol).toList(),
    );
  }

  /// [newIndex] follows the [onReorderItem] contract (already adjusted).
  Watchlist reorder(Watchlist list, int oldIndex, int newIndex) {
    final next = List<String>.from(list.symbols);
    final item = next.removeAt(oldIndex);
    next.insert(newIndex, item);
    return list.copyWith(symbols: next);
  }

  Watchlist rename(Watchlist list, String name) => list.copyWith(name: name);

  List<Watchlist> delete(List<Watchlist> all, String id) =>
      all.where((w) => w.id != id).toList(growable: false);

  List<Watchlist> replaceIn(List<Watchlist> all, Watchlist updated) {
    return all.map((w) => w.id == updated.id ? updated : w).toList();
  }
}
