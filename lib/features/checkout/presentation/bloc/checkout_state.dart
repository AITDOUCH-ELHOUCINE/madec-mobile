import 'package:equatable/equatable.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';

class CheckoutState extends Equatable {
  const CheckoutState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.paymentMethods = const [],
    this.selectedPaymentMode,
    this.cartSubtotal = 0,
    this.fixedTax = 0,
    this.dueAmount = 0,
    this.cashFeeRate = AppConfig.fixedTaxRate,
    this.errorMessage,
    this.completedOrders = const [],
  });

  final bool isLoading;
  final bool isSubmitting;
  final List<String> paymentMethods;
  final String? selectedPaymentMode;
  final double cartSubtotal;
  final double fixedTax;
  final double dueAmount;

  /// Espèces fee rate (fraction, 0.25 = 25%) sourced from the backend at load.
  final double cashFeeRate;
  final String? errorMessage;
  final List<OrderEntity> completedOrders;

  static const _unset = Object();

  CheckoutState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<String>? paymentMethods,
    Object? selectedPaymentMode = _unset,
    double? cartSubtotal,
    double? fixedTax,
    double? dueAmount,
    double? cashFeeRate,
    String? errorMessage,
    List<OrderEntity>? completedOrders,
  }) {
    return CheckoutState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      selectedPaymentMode: identical(selectedPaymentMode, _unset)
          ? this.selectedPaymentMode
          : selectedPaymentMode as String?,
      cartSubtotal: cartSubtotal ?? this.cartSubtotal,
      fixedTax: fixedTax ?? this.fixedTax,
      dueAmount: dueAmount ?? this.dueAmount,
      cashFeeRate: cashFeeRate ?? this.cashFeeRate,
      errorMessage: errorMessage,
      completedOrders: completedOrders ?? this.completedOrders,
    );
  }

  static ({double fixedTax, double dueAmount}) computeTax(
    double subtotal,
    String? paymentMode,
    double rate,
  ) {
    if (paymentMode == 'especes') {
      final tax = double.parse(
        (subtotal * rate).toStringAsFixed(2),
      );
      return (fixedTax: tax, dueAmount: subtotal + tax);
    }
    return (fixedTax: 0, dueAmount: subtotal);
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        paymentMethods,
        selectedPaymentMode,
        cartSubtotal,
        fixedTax,
        dueAmount,
        cashFeeRate,
        errorMessage,
        completedOrders,
      ];
}
