import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/orders/domain/repositories/orders_repository.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_event.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._repository) : super(const OrdersState()) {
    on<OrdersLoadRequested>(_onLoad);
    on<OrdersCleared>((event, emit) => emit(const OrdersState()));
  }

  final OrdersRepository _repository;

  Future<void> _onLoad(OrdersLoadRequested event, Emitter<OrdersState> emit) async {
    if (!event.silent) {
      emit(state.copyWith(isLoading: true, errorMessage: null));
    }
    try {
      final page = await _repository.getMyOrders();
      final orders = await Future.wait(page.items.map(_enrichWithPreview));
      emit(state.copyWith(isLoading: false, orders: orders));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: ApiErrorMapper.fromException(e)));
    }
  }

  Future<OrderEntity> _enrichWithPreview(OrderEntity order) async {
    final hasImages = order.lines.isNotEmpty &&
        order.lines.every(
          (line) => line.imagePath != null && line.imagePath!.trim().isNotEmpty,
        );
    if (hasImages && order.lineCount != null) return order;

    try {
      final lines = await _repository.getOrderLines(order.id);
      return OrderEntity(
        id: order.id,
        sorderCode: order.sorderCode,
        status: order.status,
        amount: order.amount,
        dueamount: order.dueamount,
        blAmount: order.blAmount,
        fixedtax: order.fixedtax,
        paymentMode: order.paymentMode,
        notes: order.notes,
        createdAt: order.createdAt,
        updatedAt: order.updatedAt,
        lines: lines.take(3).toList(),
        lineCount: lines.length,
        statusHistory: order.statusHistory,
      );
    } catch (_) {
      return order;
    }
  }
}
