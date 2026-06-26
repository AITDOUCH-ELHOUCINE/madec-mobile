import 'package:flutter/foundation.dart';
import 'package:my_madec/features/cart/domain/repositories/cart_repository.dart';

class CartService {
  CartService._();
  static final CartService instance = CartService._();

  CartRepository? _repository;
  final ValueNotifier<double> totalNotifier = ValueNotifier<double>(0);
  final ValueNotifier<double?> plafondRemainingNotifier = ValueNotifier<double?>(null);
  final ValueNotifier<double?> plafondMensuelNotifier = ValueNotifier<double?>(null);

  static void bind(CartRepository repository) {
    instance._repository = repository;
    repository.addListener(instance._syncTotal);
    instance._syncTotal();
  }

  void setPlafond({double? remaining, double? mensuel}) {
    plafondRemainingNotifier.value = remaining;
    plafondMensuelNotifier.value = mensuel;
  }

  /// Monthly plafond fully consumed — no new orders allowed.
  bool get isPlafondBlocked {
    final remaining = plafondRemainingNotifier.value;
    return remaining != null && remaining <= 0;
  }

  void _syncTotal() {
    totalNotifier.value = _repository?.total ?? 0;
  }
}
