import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import '../../../../../shared/mock/models/store_mock_models.dart';
import 'package:my_madec/core/widgets/product_add_bar.dart';
import '../../../../../core/widgets/product_detail_bottom_sheet.dart';
import '../../../../../core/widgets/product_image_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

enum DiscountBadgeFormat {
  /// e.g. -15%
  percentage,
  /// e.g. -2,06 DH (promotions)
  amountDh,
}

class PromoCardItem extends StatelessWidget {
  final MockProduct product;
  final bool showNewBadge;
  final DiscountBadgeFormat discountBadgeFormat;

  const PromoCardItem({
    super.key,
    required this.product,
    this.showNewBadge = false,
    this.discountBadgeFormat = DiscountBadgeFormat.percentage,
  });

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
    if (discountBadgeFormat == DiscountBadgeFormat.amountDh) {
      final amount = _discountAmountDh();
      if (amount == null || amount <= 0) return '';
      return '-${PriceFormat.amount(amount)} DH';
    }

    final rate = product.discountRate;
    if (rate <= 0) return '';
    final text = rate == rate.roundToDouble()
        ? rate.toInt().toString()
        : rate.toStringAsFixed(1).replaceAll('.', ',');
    return '-$text%';
  }

  @override
  Widget build(BuildContext context) {
    final discountLabel = _discountLabel();
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(9),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 115,
            width: double.infinity,
            decoration: BoxDecoration(
              color: ProductImageProvider.imageBackground,
              borderRadius: BorderRadius.circular(6),
              image: DecorationImage(
                image: ProductImageProvider.resolve(product.image),
                fit: BoxFit.contain,
              ),
            ),
            child: Stack(
              children: [
                if (showNewBadge)
                  Positioned(
                    left: 0,
                    top: 10.89,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF00578F),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(4),
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                      child: Text(
                        context.s.get('common_new'),
                        style: TextStyle(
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
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD0D0),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        discountLabel,
                        style: const TextStyle(
                          color: Color(0xFFFF0000),
                          fontSize: 12,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: Text(
              product.title.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFF1E1E1E),
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                height: 1.29,
                letterSpacing: -0.40,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                product.brand,
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.40,
                ),
              ),
              Text(
                product.contenance,
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.40,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PriceFormat.dhText(
                product.price,
                style: const TextStyle(
                  color: Color(0xFF00578F),
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ProductAddBar(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => ProductDetailBottomSheet(product: product),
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
        ],
      ),
    );
  }
}
