import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/widgets/product_add_bar.dart';
import 'package:my_madec/core/widgets/product_detail_bottom_sheet.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Carte produit horizontale accueil — Figma 183px (Nouveautés / Achats fréquents).
class HomeProductCardItem extends StatelessWidget {
  const HomeProductCardItem({
    super.key,
    required this.product,
    this.showNewBadge = false,
    this.showDiscountBadge = false,
  });

  final MockProduct product;
  final bool showNewBadge;
  final bool showDiscountBadge;

  static const cardHeight = 321.0;
  static const _horizontalPadding = 16.0;
  static const _cardGap = 16.0;
  static const _visibleCards = 2;

  /// Two full cards per row on the home carousel.
  static double cardWidthOf(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return (screenWidth -
            _horizontalPadding * 2 -
            _cardGap * (_visibleCards - 1)) /
        _visibleCards;
  }

  double? _discountAmountDh() {
    final base = product.basePrice;
    final price = product.price;
    if (base != null && base > price) return base - price;
    if (base != null && product.discountRate > 0) {
      return base * product.discountRate / 100;
    }
    if (product.discountRate > 0 && price > 0) {
      final rate = product.discountRate;
      if (rate >= 100) return null;
      return price * rate / (100 - rate);
    }
    return null;
  }

  String _discountLabel() {
    final amount = _discountAmountDh();
    if (amount == null || amount <= 0) return '';
    return '-${PriceFormat.amount(amount)} DH';
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/home/products/${product.id}'),
        child: _card(context),
      );

  Widget _card(BuildContext context) {
    final discountLabel = showDiscountBadge ? _discountLabel() : '';
    final cardWidth = cardWidthOf(context);
    return SizedBox(
      width: cardWidth,
      height: cardHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 115,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductThumbnail(
                      imagePath: product.image,
                      width: double.infinity,
                      height: 115,
                      fit: BoxFit.contain,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    if (showNewBadge)
                      Positioned(
                        left: 0,
                        top: 10.89,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFF00578F),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(4),
                              bottomRight: Radius.circular(4),
                            ),
                          ),
                          child: Text(
                            context.s.get('common_new'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                        ),
                      ),
                    if (discountLabel.isNotEmpty)
                      Positioned(
                        left: 14.09,
                        top: 11.89,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD0D0),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            discountLabel,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFFF0000),
                              fontSize: 12,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1E1E1E),
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    height: 1.29,
                    letterSpacing: -0.40,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 22,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF979797),
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          height: 1.57,
                          letterSpacing: -0.40,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.contenance,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Color(0xFF979797),
                        fontSize: 14,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        height: 1.57,
                        letterSpacing: -0.40,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              PriceFormat.dhText(
                product.price,
                style: const TextStyle(
                  color: Color(0xFF00578F),
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  height: 1.13,
                  letterSpacing: 0.10,
                ),
              ),
              const SizedBox(height: 20),
              ProductAddBar(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) =>
                        ProductDetailBottomSheet(product: product),
                  ).then((quantity) {
                    if (quantity != null && context.mounted) {
                      context.read<CartBloc>().add(
                            CartProductAdded(
                              ProductEntity(
                                id: product.id,
                                productCode: product.productCode,
                                name: product.title,
                                gamme: product.brand,
                                unit: product.contenance,
                                finalPrice: product.price,
                                imagePath: product.image,
                              ),
                              quantity: quantity,
                            ),
                          );
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
