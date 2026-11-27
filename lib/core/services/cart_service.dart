import 'package:flutter/foundation.dart';
import 'package:my_madec/features/cart/domain/repositories/cart_repository.dart';

class CartService {
  CartService._();
  static final CartService instance = CartService._();

  CartRepository? _repository;
  final ValueNotifier<double> totalNotifier = ValueNotifier<double>(0);

  /// Solde = `remaining` from GET /users/me/plafond.
  final ValueNotifier<double?> plafondRemainingNotifier =
      ValueNotifier<double?>(null);

  /// Monthly ceiling = `plafond_mensuel` (null = unlimited).
  final ValueNotifier<double?> plafondMensuelNotifier =
      ValueNotifier<double?>(null);

  /// Dépensé ce mois = `spent_this_month` from GET /users/me/plafond.
  final ValueNotifier<double> plafondSpentNotifier =
      ValueNotifier<double>(0);

  static void bind(CartRepository repository) {
    instance._repository = repository;
    repository.addListener(instance._syncTotal);
    instance._syncTotal();
  }

  /// Updates plafond state.
  ///
  /// - [overwrite] true: replace values (use after GET /users/me/plafond).
  /// - [overwrite] false: only set non-null fields (merge; use for dashboard).
  /// - [clear] true: reset to null / 0 (logout / unlimited).
  void setPlafond({
    double? remaining,
    double? mensuel,
    double? spent,
    bool clear = false,
    bool overwrite = false,
  }) {
    if (clear) {
      plafondRemainingNotifier.value = null;
      plafondMensuelNotifier.value = null;
      plafondSpentNotifier.value = 0;
      return;
    }
    if (overwrite) {
      plafondRemainingNotifier.value = remaining;
      plafondMensuelNotifier.value = mensuel;
      if (spent != null) {
        plafondSpentNotifier.value = spent;
      }
      return;
    }
    if (remaining != null) {
      plafondRemainingNotifier.value = remaining;
    }
    if (mensuel != null) {
      plafondMensuelNotifier.value = mensuel;
    }
    if (spent != null) {
      plafondSpentNotifier.value = spent;
    }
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
