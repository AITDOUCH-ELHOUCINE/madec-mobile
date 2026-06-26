import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/features/cart/domain/repositories/cart_repository.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._repository) : super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<CartProductAdded>(_onAdd);
    on<CartQuantityChanged>(_onQuantity);
    on<CartItemRemoved>(_onRemove);
    on<CartCleared>(_onClear);
  }

  final CartRepository _repository;

  CartState _buildState() => CartState(
        items: _repository.items,
        total: _repository.total,
        totalQuantity: _repository.totalQuantity,
      );

  void _onStarted(CartStarted event, Emitter<CartState> emit) => emit(_buildState());

  void _onAdd(CartProductAdded event, Emitter<CartState> emit) {
    _repository.addProduct(event.product, quantity: event.quantity);
    emit(_buildState());
  }

  void _onQuantity(CartQuantityChanged event, Emitter<CartState> emit) {
    _repository.updateQuantity(event.productCode, event.quantity);
    emit(_buildState());
  }

  void _onRemove(CartItemRemoved event, Emitter<CartState> emit) {
    _repository.removeItem(event.productCode);
    emit(_buildState());
  }

  void _onClear(CartCleared event, Emitter<CartState> emit) {
    _repository.clear();
    emit(_buildState());
  }
}
