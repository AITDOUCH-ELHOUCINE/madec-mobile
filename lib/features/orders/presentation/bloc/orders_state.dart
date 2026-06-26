import 'package:equatable/equatable.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';

class OrdersState extends Equatable {
  const OrdersState({
    this.isLoading = false,
    this.errorMessage,
    this.orders = const [],
  });

  final bool isLoading;
  final String? errorMessage;
  final List<OrderEntity> orders;

  List<OrderEntity> get activeOrders => orders.where((o) => o.isActive).toList();
  List<OrderEntity> get pastOrders => orders.where((o) => !o.isActive).toList();

  OrdersState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<OrderEntity>? orders,
  }) {
    return OrdersState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      orders: orders ?? this.orders,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, orders];
}
