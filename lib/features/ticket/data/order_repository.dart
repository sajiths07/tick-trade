import 'order.dart';

/// Persistence contract for order history.
abstract class OrderRepository {
  Future<List<Order>> load();
  Future<void> save(List<Order> orders);
}
