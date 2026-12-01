import 'package:my_madec/core/network/paginated_response.dart';
import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';
import 'package:my_madec/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/orders/domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl({required OrdersRemoteDataSource remote}) : _remote = remote;
  final OrdersRemoteDataSource _remote;

  @override
  Future<PaginatedResponse<OrderEntity>> getMyOrders({int page = 1, String? status}) =>
      _remote.getMyOrders(page: page, status: status);

  @override
  Future<OrderEntity> getOrderById(int id) => _remote.getOrderById(id);

  @override
  Future<List<OrderLineEntity>> getOrderLines(int orderId) =>
      _remote.getOrderLines(orderId);

  @override
  Future<List<OrderStatusHistoryEntity>> getStatusHistory(int orderId) =>
      _remote.getStatusHistory(orderId);

  @override
  Future<List<OrderEntity>> createOrder(
    List<CartItemEntity> items, {
    String? notes,
    String? paymentMode,
    String? idempotencyKey,
  }) =>
      _remote.createOrder(
        lines: items.map((e) => e.toOrderLineJson()).toList(),
        notes: notes,
        paymentMode: paymentMode,
        idempotencyKey: idempotencyKey,
      );

  @override
  Future<OrderEntity> cancelOrder(int orderId) => _remote.cancelOrder(orderId);
}
