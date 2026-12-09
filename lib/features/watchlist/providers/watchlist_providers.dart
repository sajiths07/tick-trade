import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/failures.dart';
import '../data/shared_prefs_watchlist_repository.dart';
import '../data/watchlist.dart';
import '../data/watchlist_repository.dart';
import '../domain/watchlist_ops.dart';
import '../domain/watchlist_validator.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  return SharedPrefsWatchlistRepository();
});

final watchlistValidatorProvider = Provider<WatchlistValidator>((ref) {
  return const WatchlistValidator();
});

/// Selected watchlist id for the chip bar / tabs.
final selectedWatchlistIdProvider = StateProvider<String?>((ref) => null);

final watchlistsProvider =
    StateNotifierProvider<WatchlistsNotifier, AsyncValue<List<Watchlist>>>((
      ref,
    ) {
      return WatchlistsNotifier(
        ref.watch(watchlistRepositoryProvider),
        ref.watch(watchlistValidatorProvider),
      );
    });

class WatchlistsNotifier extends StateNotifier<AsyncValue<List<Watchlist>>> {
  WatchlistsNotifier(this._repo, this._validator)
    : super(const AsyncValue.loading()) {
    reload();
  }

  final WatchlistRepository _repo;
  final WatchlistValidator _validator;
  final _ops = const WatchlistOps();
  final _uuid = const Uuid();

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_repo.load);
  }

  List<Watchlist> get _current => state.valueOrNull ?? const [];

  Future<void> _persist(List<Watchlist> next) async {
    await _repo.save(next);
    state = AsyncValue.data(next);
  }

  Future<Watchlist> create(String rawName) async {
    final name = _validator.validateName(rawName, existing: _current);
    final list = Watchlist(id: _uuid.v4(), name: name, symbols: const []);
    await _persist([..._current, list]);
    return list;
  }

  Future<void> rename(String id, String rawName) async {
    final name = _validator.validateName(
      rawName,
      existing: _current,
      excludeId: id,
    );
    final target = _current.firstWhere((w) => w.id == id);
    await _persist(_ops.replaceIn(_current, _ops.rename(target, name)));
  }

  Future<void> delete(String id) async {
    if (_current.length <= 1) {
      throw const ValidationFailure('At least one watchlist is required');
    }
    await _persist(_ops.delete(_current, id));
  }

  Future<void> addSymbols(String id, Iterable<String> symbols) async {
    final target = _current.firstWhere((w) => w.id == id);
    await _persist(
      _ops.replaceIn(_current, _ops.addSymbols(target, symbols)),
    );
  }

  Future<void> removeSymbol(String id, String symbol) async {
    final target = _current.firstWhere((w) => w.id == id);
    await _persist(
      _ops.replaceIn(_current, _ops.removeSymbol(target, symbol)),
    );
  }

  /// Reorders using the [onReorderItem] contract (newIndex already adjusted).
  Future<void> reorder(String id, int oldIndex, int newIndex) async {
    final target = _current.firstWhere((w) => w.id == id);
    await _persist(
      _ops.replaceIn(_current, _ops.reorder(target, oldIndex, newIndex)),
    );
  }
}
