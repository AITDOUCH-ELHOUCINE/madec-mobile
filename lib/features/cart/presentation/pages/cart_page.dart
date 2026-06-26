import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_state.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/widgets/cart_limit_pill.dart';
import 'package:my_madec/features/cart/presentation/widgets/cart_remove_product_sheet.dart';

// ---------------------------------------------------------------------------
// CartPage
// ---------------------------------------------------------------------------
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final items = cartState.items;
        final total = cartState.total;
        final totalProducts = cartState.totalQuantity;
        final colors = context.appColors;
        final s = context.s;

        return ListenableBuilder(
          listenable: Listenable.merge([
            CartService.instance.plafondRemainingNotifier,
            CartService.instance.plafondMensuelNotifier,
          ]),
          builder: (context, _) {
            final plafond = CartService.instance.plafondRemainingNotifier.value;
            final plafondMensuel =
                CartService.instance.plafondMensuelNotifier.value;
            final soldeRestant =
                plafond != null ? plafond - total : null;
            final plafondExceeded =
                plafond != null && total > plafond;

            return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.iconButtonBackground,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(
          s.get('cart_title'),
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: CartLimitPill(
                  total: total,
                  plafondMensuel: plafondMensuel,
                  exceeded: plafondExceeded,
                  icon: Icons.account_balance_wallet_outlined,
                ),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? _buildEmptyCart(s)
          : _buildCart(
              strings: s,
              items: items,
              total: total,
              totalProducts: totalProducts,
              plafondRemaining: plafond,
              soldeRestant: soldeRestant,
              plafondExceeded: plafondExceeded,
            ),
            );
          },
        );
      },
    );
  }

  // -------------------------------------------------------------------------
  // Empty state
  // -------------------------------------------------------------------------
  Future<void> _onDecreaseQuantity(CartItemEntity item) async {
    if (item.quantity > 1) {
      context.read<CartBloc>().add(
            CartQuantityChanged(item.productCode, item.quantity - 1),
          );
      return;
    }

    final confirmed = await CartRemoveProductSheet.show(context);
    if (!mounted || !confirmed) return;

    context.read<CartBloc>().add(CartItemRemoved(item.productCode));
  }

  Widget _buildEmptyCart(AppStrings s) {
    final colors = context.appColors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: colors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            s.get('cart_empty_title'),
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 18,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.get('cart_empty_hint'),
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 14,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Main cart layout
  // -------------------------------------------------------------------------
  Widget _buildCart({
    required AppStrings strings,
    required List<CartItemEntity> items,
    required double total,
    required int totalProducts,
    required double? plafondRemaining,
    required double? soldeRestant,
    required bool plafondExceeded,
  }) {
    final colors = context.appColors;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            children: [
              // Header -------------------------------------------------------
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      strings.get('cart_order_title'),
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 20,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      strings.get(
                        totalProducts > 1
                            ? 'cart_products_many'
                            : 'cart_products_one',
                        params: {'count': '$totalProducts'},
                      ),
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Product cards ------------------------------------------------
              ...List.generate(items.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                  child: _buildProductCard(items[index]),
                );
              }),
            ],
          ),
        ),

        // Récapitulatif — fixed above button ---------------------------------
        _buildRecap(
          strings: strings,
          total: total,
          plafondRemaining: plafondRemaining,
          soldeRestant: soldeRestant,
          plafondExceeded: plafondExceeded,
          totalProducts: totalProducts,
        ),

        // Bottom CTA button --------------------------------------------------
        _buildBottomBar(strings: strings, plafondExceeded: plafondExceeded),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Product card
  // -------------------------------------------------------------------------
  Widget _buildProductCard(CartItemEntity item) {
    final colors = context.appColors;
    final imageProvider = ProductImageProvider.resolve(item.imagePath);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: ProductImageProvider.imageBackground,
              borderRadius: BorderRadius.circular(6),
              image: DecorationImage(
                image: imageProvider,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Info + controls
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  item.title,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.10,
                    height: 1.13,
                  ),
                ),
                const SizedBox(height: 4),
                // Brand
                Text(
                  item.brand,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    height: 1.29,
                  ),
                ),
                const SizedBox(height: 2),
                // Weight
                Text(
                  item.contenance,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    height: 1.29,
                  ),
                ),
                const SizedBox(height: 15),

                // Quantity controls + price
                Row(
                  children: [
                    // Minus
                    GestureDetector(
                      onTap: () => _onDecreaseQuantity(item),
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4EFF6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.remove,
                          size: 19,
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                    // Quantity
                    SizedBox(
                      width: 41,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          height: 1.13,
                        ),
                      ),
                    ),

                    // Plus
                    GestureDetector(
                      onTap: () {
                        context.read<CartBloc>().add(
                              CartQuantityChanged(
                                item.productCode,
                                item.quantity + 1,
                              ),
                            );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Item total price
                    PriceFormat.dhText(
                      item.lineTotal,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Récapitulatif section
  // -------------------------------------------------------------------------
  Widget _buildRecap({
    required AppStrings strings,
    required double total,
    required double? plafondRemaining,
    required double? soldeRestant,
    required bool plafondExceeded,
    required int totalProducts,
  }) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: colors.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              strings.get('cart_recap_title'),
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (plafondRemaining != null) ...[
            _buildRecapRow(
              label: strings.get('cart_plafond_remaining'),
              value: PriceFormat.dh(plafondRemaining),
            ),
            if (soldeRestant != null)
              _buildRecapRow(
                label: strings.get('cart_balance_after'),
                value: PriceFormat.dh(soldeRestant),
                valueColor: plafondExceeded ? Colors.red.shade700 : null,
              ),
          ],
          _buildRecapRow(
            label: strings.get('cart_total'),
            value: PriceFormat.dh(total),
            valueBold: true,
          ),
          if (plafondExceeded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                strings.get('cart_plafond_exceeded'),
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 13,
                  fontFamily: 'Inter',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecapRow({
    required String label,
    required String value,
    bool valueBold = false,
    Color? valueColor,
  }) {
    final colors = context.appColors;
    return Column(
      children: [
        Divider(
          height: 1,
          thickness: 1,
          color: colors.border,
          indent: 16,
          endIndent: 16,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: valueColor ?? colors.textPrimary,
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: valueBold ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Bottom action bar
  // -------------------------------------------------------------------------
  Widget _buildBottomBar({
    required AppStrings strings,
    required bool plafondExceeded,
  }) {
    final colors = context.appColors;
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: plafondExceeded ? null : () => context.push('/cart/checkout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
          child: Text(
            strings.get('cart_validate'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 1.50,
            ),
          ),
        ),
      ),
    );
  }
}
