import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ticket/data/order.dart';
import '../../ticket/data/order_repository.dart';
import '../../ticket/data/shared_prefs_order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return SharedPrefsOrderRepository();
});

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<List<Order>>>((ref) {
      return OrdersNotifier(ref.watch(orderRepositoryProvider));
    });

class OrdersNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  OrdersNotifier(this._repo) : super(const AsyncValue.loading()) {
    reload();
  }

  final OrderRepository _repo;

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_repo.load);
  }

  Future<void> prepend(Order order) async {
    final current = List<Order>.from(state.valueOrNull ?? const []);
    current.insert(0, order);
    await _repo.save(current);
    state = AsyncValue.data(current);
  }

  Future<void> replaceAll(List<Order> orders) async {
    await _repo.save(orders);
    state = AsyncValue.data(orders);
  }
}
