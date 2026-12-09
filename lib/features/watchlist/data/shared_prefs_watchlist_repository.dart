import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/failures.dart';
import 'watchlist.dart';
import 'watchlist_repository.dart';

const _kWatchlistsKey = 'ticktrade.watchlists';

/// SharedPreferences-backed watchlist store with corrupt-data fallback.
class SharedPrefsWatchlistRepository implements WatchlistRepository {
  SharedPrefsWatchlistRepository({
    SharedPreferences? prefs,
    Uuid? uuid,
  }) : _prefsFuture = prefs != null
           ? Future.value(prefs)
           : SharedPreferences.getInstance(),
       _uuid = uuid ?? const Uuid();

  final Future<SharedPreferences> _prefsFuture;
  final Uuid _uuid;

  @override
  Future<List<Watchlist>> load() async {
    try {
      final prefs = await _prefsFuture;
      final raw = prefs.getString(_kWatchlistsKey);
      if (raw == null || raw.isEmpty) {
        return [_defaultWatchlist()];
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [_defaultWatchlist()];
      }
      final lists = <Watchlist>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final wl = Watchlist.fromJson(item);
          if (wl.id.isNotEmpty && wl.name.isNotEmpty) {
            lists.add(wl);
          }
        } else if (item is Map) {
          final wl = Watchlist.fromJson(Map<String, dynamic>.from(item));
          if (wl.id.isNotEmpty && wl.name.isNotEmpty) {
            lists.add(wl);
          }
        }
      }
      if (lists.isEmpty) return [_defaultWatchlist()];
      return lists;
    } on Object {
      return [_defaultWatchlist()];
    }
  }

  @override
  Future<void> save(List<Watchlist> watchlists) async {
    try {
      final prefs = await _prefsFuture;
      final encoded = jsonEncode(watchlists.map((w) => w.toJson()).toList());
      await prefs.setString(_kWatchlistsKey, encoded);
    } on Object catch (e) {
      throw StorageFailure('Failed to save watchlists: $e');
    }
  }

  Watchlist _defaultWatchlist() => Watchlist(
    id: _uuid.v4(),
    name: kDefaultWatchlistName,
    symbols: const [],
  );
}
