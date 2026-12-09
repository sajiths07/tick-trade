import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/errors/failures.dart';
import 'order.dart';
import 'order_repository.dart';

const _kOrdersKey = 'ticktrade.orders';

/// SharedPreferences order history with corrupt-data fallback to empty.
class SharedPrefsOrderRepository implements OrderRepository {
  SharedPrefsOrderRepository({SharedPreferences? prefs})
    : _prefsFuture = prefs != null
          ? Future.value(prefs)
          : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  @override
  Future<List<Order>> load() async {
    try {
      final prefs = await _prefsFuture;
      final raw = prefs.getString(_kOrdersKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final orders = <Order>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final o = Order.tryFromJson(item);
          if (o != null) orders.add(o);
        } else if (item is Map) {
          final o = Order.tryFromJson(Map<String, dynamic>.from(item));
          if (o != null) orders.add(o);
        }
      }
      return orders;
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> save(List<Order> orders) async {
    try {
      final prefs = await _prefsFuture;
      final encoded = jsonEncode(orders.map((o) => o.toJson()).toList());
      await prefs.setString(_kOrdersKey, encoded);
    } on Object catch (e) {
      throw StorageFailure('Failed to save orders: $e');
    }
  }
}
