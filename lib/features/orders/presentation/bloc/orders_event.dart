import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();
  @override
  List<Object?> get props => [];
}

class OrdersLoadRequested extends OrdersEvent {
  const OrdersLoadRequested({this.silent = false});

  final bool silent;

  @override
  List<Object?> get props => [silent];
}

/// Drops the previous user's orders at logout.
class OrdersCleared extends OrdersEvent {
  const OrdersCleared();
}
