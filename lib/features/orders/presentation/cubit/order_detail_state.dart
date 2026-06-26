part of 'order_detail_cubit.dart';

class OrderDetailState extends Equatable {
  const OrderDetailState({
    this.isLoading = false,
    this.errorMessage,
    this.order,
    this.lines = const [],
    this.history = const [],
  });

  final bool isLoading;
  final String? errorMessage;
  final OrderEntity? order;
  final List<OrderLineEntity> lines;
  final List<OrderStatusHistoryEntity> history;

  OrderDetailState copyWith({
    bool? isLoading,
    String? errorMessage,
    OrderEntity? order,
    List<OrderLineEntity>? lines,
    List<OrderStatusHistoryEntity>? history,
  }) {
    return OrderDetailState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      order: order ?? this.order,
      lines: lines ?? this.lines,
      history: history ?? this.history,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, order, lines, history];
}
