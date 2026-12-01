import 'dart:convert';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/features/auth/domain/usecases/get_plafond_usecase.dart';
import 'package:my_madec/features/cart/domain/repositories/cart_repository.dart';
import 'package:my_madec/features/checkout/data/datasources/payment_remote_datasource.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/orders/domain/repositories/orders_repository.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc({
    required OrdersRepository ordersRepository,
    required CartRepository cartRepository,
    PaymentRemoteDataSource? paymentRemoteDataSource,
    GetPlafondUseCase? getPlafondUseCase,
  })  : _ordersRepository = ordersRepository,
        _cartRepository = cartRepository,
        _paymentRemoteDataSource = paymentRemoteDataSource,
        _getPlafondUseCase = getPlafondUseCase,
        super(const CheckoutState()) {
    on<CheckoutLoadRequested>(_onLoad);
    on<CheckoutPaymentModeChanged>(_onPaymentModeChanged);
    on<CheckoutSubmitRequested>(_onSubmit);
  }

  final OrdersRepository _ordersRepository;
  final CartRepository _cartRepository;
  final PaymentRemoteDataSource? _paymentRemoteDataSource;
  final GetPlafondUseCase? _getPlafondUseCase;

  String? _idempotencyKey;
  String? _idempotencySignature;

  /// Same cart, notes and payment mode → same key, so a retry cannot duplicate.
  String _keyFor(String signature) {
    if (_idempotencyKey == null || _idempotencySignature != signature) {
      final random = Random.secure();
      _idempotencyKey = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      _idempotencySignature = signature;
    }
    return _idempotencyKey!;
  }

  Future<void> _refreshPlafond() async {
    final useCase = _getPlafondUseCase;
    if (useCase == null) return;
    try {
      final plafond = await useCase();
      CartService.instance.setPlafond(
        remaining: plafond.remaining,
        mensuel: plafond.plafondMensuel,
        spent: plafond.spentThisMonth,
        overwrite: true,
      );
    } catch (_) {}
  }

  Future<void> _onLoad(
    CheckoutLoadRequested event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      errorMessage: null,
      completedOrders: const [],
    ));
    final subtotal = _cartRepository.total;
    await _refreshPlafond();
    final remote = _paymentRemoteDataSource;
    // Never blocks checkout: getCashFeeRate falls back to AppConfig.fixedTaxRate.
    final rate =
        remote != null ? await remote.getCashFeeRate() : AppConfig.fixedTaxRate;
    try {
      final methods = remote != null
          ? await remote.getMyPaymentMethods()
          : const ['especes'];
      final normalized = methods.isEmpty ? const ['especes'] : methods;
      // Un seul mode → sélection auto (pas de choix utilisateur).
      final selected = normalized.length == 1 ? normalized.first : null;
      final tax = CheckoutState.computeTax(subtotal, selected, rate);
      emit(
        state.copyWith(
          isLoading: false,
          paymentMethods: normalized,
          selectedPaymentMode: selected,
          cartSubtotal: subtotal,
          cashFeeRate: rate,
          fixedTax: tax.fixedTax,
          dueAmount: tax.dueAmount,
          errorMessage: null,
        ),
      );
    } catch (_) {
      const fallback = ['especes'];
      final tax = CheckoutState.computeTax(subtotal, fallback.first, rate);
      emit(
        state.copyWith(
          isLoading: false,
          paymentMethods: fallback,
          selectedPaymentMode: fallback.first,
          cartSubtotal: subtotal,
          cashFeeRate: rate,
          fixedTax: tax.fixedTax,
          dueAmount: tax.dueAmount,
          errorMessage: null,
        ),
      );
    }
  }

  void _onPaymentModeChanged(
    CheckoutPaymentModeChanged event,
    Emitter<CheckoutState> emit,
  ) {
    if (!state.paymentMethods.contains(event.mode)) return;
    final tax =
        CheckoutState.computeTax(state.cartSubtotal, event.mode, state.cashFeeRate);
    emit(state.copyWith(
      selectedPaymentMode: event.mode,
      fixedTax: tax.fixedTax,
      dueAmount: tax.dueAmount,
    ));
  }

  Future<void> _onSubmit(
    CheckoutSubmitRequested event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state.isSubmitting) return; // double tap
    if (_cartRepository.items.isEmpty) {
      emit(state.copyWith(errorMessage: AppStrings.I.get('error_cart_empty')));
      return;
    }
    final invalidLine = _cartRepository.items
        .where((i) => i.productCode.isEmpty)
        .toList();
    if (invalidLine.isNotEmpty) {
      emit(state.copyWith(
        errorMessage: AppStrings.I.get('error_cart_invalid_product'),
      ));
      return;
    }
    var paymentMode = event.paymentMode ?? state.selectedPaymentMode;
    if (paymentMode == null && state.paymentMethods.length == 1) {
      paymentMode = state.paymentMethods.first;
    }
    if (paymentMode == null ||
        !state.paymentMethods.contains(paymentMode)) {
      emit(state.copyWith(
        errorMessage: AppStrings.I.get('checkout_no_payment'),
      ));
      return;
    }
    final dueAmount =
        CheckoutState.computeTax(state.cartSubtotal, paymentMode, state.cashFeeRate)
            .dueAmount;
    final plafondError = _plafondExceededMessage(dueAmount);
    if (plafondError != null) {
      emit(state.copyWith(errorMessage: plafondError));
      return;
    }

    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    final signature = jsonEncode([
      _cartRepository.items.map((e) => e.toOrderLineJson()).toList(),
      event.notes,
      paymentMode,
    ]);
    try {
      final orders = await _ordersRepository.createOrder(
        _cartRepository.items,
        notes: event.notes,
        paymentMode: paymentMode,
        idempotencyKey: _keyFor(signature),
      );
      _idempotencyKey = null;
      _cartRepository.clear();
      emit(state.copyWith(isSubmitting: false, completedOrders: orders));
    } catch (e) {
      final recovered = await _recoverOrderAfterServerError(e);
      if (recovered != null) {
        _idempotencyKey = null;
        _cartRepository.clear();
        emit(state.copyWith(isSubmitting: false, completedOrders: recovered));
        return;
      }
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  String? _plafondExceededMessage(double dueAmount) {
    final remaining = CartService.instance.plafondRemainingNotifier.value;
    if (remaining == null || dueAmount <= remaining) return null;
    return AppStrings.I.get(
      'error_plafond_exceeded_remaining',
      params: {'amount': remaining.toStringAsFixed(2)},
    );
  }

  /// Backend may return 500 after the order was already saved (response serialization bug).
  Future<List<OrderEntity>?> _recoverOrderAfterServerError(Object error) async {
    if (error is! DioException) return null;
    final status = error.response?.statusCode;
    if (status == null || status < 500) return null;

    try {
      final recent = await _ordersRepository.getMyOrders(page: 1);
      if (recent.items.isEmpty) return null;

      final latest = recent.items.first;
      final createdAt = latest.createdAt;
      if (latest.status != 'pending' || createdAt == null) return null;
      if (DateTime.now().difference(createdAt.toLocal()).inMinutes > 3) {
        return null;
      }

      return [latest];
    } catch (_) {
      return null;
    }
  }
}
