import 'package:equatable/equatable.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class CartStarted extends CartEvent {}

class CartProductAdded extends CartEvent {
  const CartProductAdded(this.product, {this.quantity = 1});
  final ProductEntity product;
  final int quantity;
  @override
  List<Object?> get props => [product, quantity];
}

class CartQuantityChanged extends CartEvent {
  const CartQuantityChanged(this.productCode, this.quantity);
  final String productCode;
  final int quantity;
  @override
  List<Object?> get props => [productCode, quantity];
}

class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.productCode);
  final String productCode;
  @override
  List<Object?> get props => [productCode];
}

class CartCleared extends CartEvent {}
