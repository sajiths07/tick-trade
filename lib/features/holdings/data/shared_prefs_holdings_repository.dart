import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/errors/failures.dart';
import 'holding.dart';
import 'holdings_repository.dart';

const _kHoldingsKey = 'ticktrade.holdings';

/// SharedPreferences holdings store with corrupt-data fallback to empty.
class SharedPrefsHoldingsRepository implements HoldingsRepository {
  SharedPrefsHoldingsRepository({SharedPreferences? prefs})
    : _prefsFuture = prefs != null
          ? Future.value(prefs)
          : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  @override
  Future<List<Holding>> load() async {
    try {
      final prefs = await _prefsFuture;
      final raw = prefs.getString(_kHoldingsKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final holdings = <Holding>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final h = Holding.tryFromJson(item);
          if (h != null) holdings.add(h);
        } else if (item is Map) {
          final h = Holding.tryFromJson(Map<String, dynamic>.from(item));
          if (h != null) holdings.add(h);
        }
      }
      return holdings;
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> save(List<Holding> holdings) async {
    try {
      final prefs = await _prefsFuture;
      final encoded = jsonEncode(holdings.map((h) => h.toJson()).toList());
      await prefs.setString(_kHoldingsKey, encoded);
    } on Object catch (e) {
      throw StorageFailure('Failed to save holdings: $e');
    }
  }
}
