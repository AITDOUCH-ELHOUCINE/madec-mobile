import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';

/// Ids being reordered, so a double tap doesn't add the quantities twice.
final Set<int> _inFlight = {};

/// "Recommander": puts the lines of a past order back into the cart, at the
/// current prices, then opens the cart.
Future<void> reorderToCart(BuildContext context, int orderId) async {
  if (!_inFlight.add(orderId)) return;
  final cart = context.read<CartBloc>();
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final strings = context.s;
  try {
    final lines = await ServiceLocator.ordersRepository.getOrderLines(orderId);
    var added = 0;
    var missing = 0;
    for (final line in lines) {
      try {
        final product = await ServiceLocator.productsRepository
            .getProductByCode(line.productCode);
        if (!product.isActive) {
          missing++;
          continue;
        }
        final quantity = line.quantity.round();
        cart.add(CartProductAdded(product, quantity: quantity < 1 ? 1 : quantity));
        added++;
      } catch (_) {
        missing++;
      }
    }
    if (missing > 0 || added == 0) {
      messenger.showSnackBar(SnackBar(
        content: Text(
          strings.get('reorder_unavailable', params: {'count': '$missing'}),
        ),
      ));
    }
    if (added > 0) router.push('/cart');
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(ApiErrorMapper.fromException(e))),
    );
  } finally {
    _inFlight.remove(orderId);
  }
}
