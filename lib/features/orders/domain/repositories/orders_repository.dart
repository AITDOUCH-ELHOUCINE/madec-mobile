import 'package:my_madec/core/network/paginated_response.dart';
import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';

abstract class OrdersRepository {
  Future<PaginatedResponse<OrderEntity>> getMyOrders({int page = 1, String? status});
  Future<OrderEntity> getOrderById(int id);
  Future<List<OrderLineEntity>> getOrderLines(int orderId);
  Future<List<OrderStatusHistoryEntity>> getStatusHistory(int orderId);
  Future<List<OrderEntity>> createOrder(
    List<CartItemEntity> items, {
    String? notes,
    String? paymentMode,
    String? idempotencyKey,
  });
  Future<OrderEntity> cancelOrder(int orderId);
}
