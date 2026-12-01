import 'package:my_madec/core/network/paginated_response.dart';
import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/orders/domain/repositories/orders_repository.dart';
import 'package:my_madec/shared/mock/repositories/store_mock_repository.dart';

class OrdersRepositoryMockImpl implements OrdersRepository {
  OrdersRepositoryMockImpl(this._mockRepository);

  final StoreMockRepository _mockRepository;

  @override
  Future<PaginatedResponse<OrderEntity>> getMyOrders({
    int page = 1,
    String? status,
  }) async {
    final orders = await _mockRepository.getOrders();
    return PaginatedResponse(
      items: orders,
      total: orders.length,
      page: 1,
      pageSize: orders.length,
      pages: 1,
    );
  }

  @override
  Future<OrderEntity> getOrderById(int id) async {
    final orders = await _mockRepository.getOrders();
    return orders.firstWhere((o) => o.id == id, orElse: () => orders.first);
  }

  @override
  Future<List<OrderLineEntity>> getOrderLines(int orderId) async => [];

  @override
  Future<List<OrderStatusHistoryEntity>> getStatusHistory(int orderId) async =>
      [];

  @override
  Future<List<OrderEntity>> createOrder(
    List<CartItemEntity> items, {
    String? notes,
    String? paymentMode,
    String? idempotencyKey,
  }) async {
    final order = await _mockRepository.createOrder(
      items,
      notes: notes,
      paymentMode: paymentMode,
    );
    return [order];
  }

  @override
  Future<OrderEntity> cancelOrder(int orderId) async {
    return getOrderById(orderId);
  }
}
