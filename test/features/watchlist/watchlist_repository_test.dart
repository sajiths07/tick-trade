import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tick_trade/core/constants/app_constants.dart';
import 'package:tick_trade/features/watchlist/data/shared_prefs_watchlist_repository.dart';
import 'package:tick_trade/features/watchlist/data/watchlist.dart';
import 'package:tick_trade/features/watchlist/domain/watchlist_validator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPrefsWatchlistRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('round-trips watchlists and symbols', () async {
      final repo = SharedPrefsWatchlistRepository();
      final lists = [
        const Watchlist(
          id: 'w1',
          name: 'Tech',
          symbols: ['TCS', 'INFY'],
        ),
        const Watchlist(
          id: 'w2',
          name: 'Banks',
          symbols: ['HDFCBANK', 'SBIN'],
        ),
      ];
      await repo.save(lists);
      final loaded = await repo.load();
      expect(loaded, lists);
    });

    test('falls back to default on missing data', () async {
      final repo = SharedPrefsWatchlistRepository();
      final loaded = await repo.load();
      expect(loaded.length, 1);
      expect(loaded.first.name, kDefaultWatchlistName);
      expect(loaded.first.symbols, isEmpty);
    });

    test('falls back to default on corrupt JSON', () async {
      SharedPreferences.setMockInitialValues({
        'ticktrade.watchlists': '{not-json',
      });
      final repo = SharedPrefsWatchlistRepository();
      final loaded = await repo.load();
      expect(loaded.length, 1);
      expect(loaded.first.name, kDefaultWatchlistName);
    });

    test('falls back when payload is wrong shape', () async {
      SharedPreferences.setMockInitialValues({
        'ticktrade.watchlists': '{"foo":1}',
      });
      final repo = SharedPrefsWatchlistRepository();
      final loaded = await repo.load();
      expect(loaded.length, 1);
      expect(loaded.first.name, kDefaultWatchlistName);
    });
  });

  group('WatchlistValidator', () {
    const validator = WatchlistValidator();
    final existing = [
      const Watchlist(id: '1', name: 'My Watchlist', symbols: []),
    ];

    test('rejects empty and whitespace names', () {
      expect(
        () => validator.validateName('  ', existing: existing),
        throwsA(isA<Exception>()),
      );
    });

    test('rejects duplicates case-insensitively', () {
      expect(
        () => validator.validateName('my watchlist', existing: existing),
        throwsA(isA<Exception>()),
      );
    });

    test('allows rename of same id', () {
      final name = validator.validateName(
        'My Watchlist',
        existing: existing,
        excludeId: '1',
      );
      expect(name, 'My Watchlist');
    });
  });
}
