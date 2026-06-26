import 'package:equatable/equatable.dart';
import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';

class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.total = 0,
    this.totalQuantity = 0,
  });

  final List<CartItemEntity> items;
  final double total;
  final int totalQuantity;

  @override
  List<Object?> get props => [items, total, totalQuantity];
}
