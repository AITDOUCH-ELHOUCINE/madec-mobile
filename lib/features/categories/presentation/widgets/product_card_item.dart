import 'package:flutter/material.dart';
import '../../../../../shared/mock/models/store_mock_models.dart';
import 'package:my_madec/core/widgets/product_add_bar.dart';
import '../../../../../core/widgets/product_detail_bottom_sheet.dart';
import '../../../../../core/widgets/product_image_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class ProductCardItem extends StatelessWidget {
  final MockProduct product;
  final double? width;

  const ProductCardItem({
    super.key,
    required this.product,
    this.width = 183,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 115,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ProductImageProvider.imageBackground,
              borderRadius: BorderRadius.circular(6),
              image: DecorationImage(
                image: ProductImageProvider.resolve(product.image),
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 16,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                height: 1.38,
                letterSpacing: -0.40,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.brand,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.textMuted,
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
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  height: 1.57,
                  letterSpacing: -0.40,
                ),
              ),
            ],
          ),
          const Spacer(),
          PriceFormat.dhText(
            product.price,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 1.13,
              letterSpacing: 0.10,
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
    );
  }
}
