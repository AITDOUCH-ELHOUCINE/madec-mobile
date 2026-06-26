import 'package:equatable/equatable.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();
  @override
  List<Object?> get props => [];
}

class CheckoutLoadRequested extends CheckoutEvent {}

class CheckoutPaymentModeChanged extends CheckoutEvent {
  const CheckoutPaymentModeChanged(this.mode);
  final String mode;
  @override
  List<Object?> get props => [mode];
}

class CheckoutSubmitRequested extends CheckoutEvent {
  const CheckoutSubmitRequested({this.notes, this.paymentMode});
  final String? notes;
  final String? paymentMode;
  @override
  List<Object?> get props => [notes, paymentMode];
}
