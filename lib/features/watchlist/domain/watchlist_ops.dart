import '../data/watchlist.dart';

/// Pure helpers for mutating watchlist collections.
class WatchlistOps {
  const WatchlistOps();

  List<Watchlist> addSymbols(Watchlist list, Iterable<String> symbols) {
    final next = List<String>.from(list.symbols);
    for (final s in symbols) {
      if (!next.contains(s)) next.add(s);
    }
    return _replace(list, list.copyWith(symbols: next));
  }

  List<Watchlist> removeSymbol(Watchlist list, String symbol) {
    final next = List<String>.from(list.symbols)..remove(symbol);
    return _replace(list, list.copyWith(symbols: next));
  }

  List<Watchlist> reorder(Watchlist list, int oldIndex, int newIndex) {
    var target = newIndex;
    if (oldIndex < target) target -= 1;
    final next = List<String>.from(list.symbols);
    final item = next.removeAt(oldIndex);
    next.insert(target, item);
    return _replace(list, list.copyWith(symbols: next));
  }

  List<Watchlist> rename(Watchlist list, String name) =>
      _replace(list, list.copyWith(name: name));

  List<Watchlist> delete(List<Watchlist> all, String id) =>
      all.where((w) => w.id != id).toList(growable: false);

  List<Watchlist> upsert(List<Watchlist> all, Watchlist list) {
    final index = all.indexWhere((w) => w.id == list.id);
    if (index < 0) return [...all, list];
    final next = List<Watchlist>.from(all);
    next[index] = list;
    return next;
  }

  List<Watchlist> _replace(Watchlist original, Watchlist updated) {
    // Caller must supply the full list via upsert; this helper is list-local.
    return [updated];
  }
}
