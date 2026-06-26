import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/orders/domain/repositories/orders_repository.dart';

part 'order_detail_state.dart';

/// MOB-28 + MOB-29 — Order detail with status history and polling while pending.
class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(this._repository) : super(const OrderDetailState());

  final OrdersRepository _repository;
  Timer? _pollTimer;
  int? _orderId;

  Future<void> reload() async {
    final id = _orderId;
    if (id != null) await load(id);
  }

  Future<void> load(int orderId) async {
    _orderId = orderId;
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final order = await _repository.getOrderById(orderId);
      final lines = await _repository.getOrderLines(orderId);
      final history = await _repository.getStatusHistory(orderId);
      emit(state.copyWith(
        isLoading: false,
        order: order,
        lines: lines,
        history: history,
      ));
      _syncPolling(order);
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  void _syncPolling(OrderEntity order) {
    _pollTimer?.cancel();
    if (order.status == 'pending') {
      _pollTimer = Timer.periodic(AppConfig.orderStatusPollInterval, (_) {
        _refreshStatus(order.id);
      });
    }
  }

  Future<void> _refreshStatus(int orderId) async {
    try {
      final order = await _repository.getOrderById(orderId);
      final history = await _repository.getStatusHistory(orderId);
      emit(state.copyWith(order: order, history: history));
      if (order.status != 'pending') {
        _pollTimer?.cancel();
      }
    } catch (_) {
      // Keep polling on transient errors.
    }
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
