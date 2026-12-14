import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/product_add_bar.dart';
import 'package:my_madec/core/widgets/product_detail_bottom_sheet.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class ProductCardItem extends StatelessWidget {
  const ProductCardItem({
    super.key,
    required this.product,
    this.width,
  });

  final MockProduct product;
  final double? width;

  static const cardHeight = 321.0;

  String get _title {
    final value = product.title.trim();
    return value.isEmpty ? 'Produit' : value;
  }

  String get _brand {
    final value = product.brand.trim();
    return value.isEmpty ? '—' : value;
  }

  String get _contenance => product.contenance.trim();

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/catalogue/products/${product.id}'),
        child: _card(context),
      );

  Widget _card(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      width: width,
      height: width == null ? null : cardHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 115,
                width: double.infinity,
                child: ProductThumbnail(
                  imagePath: product.image.trim().isEmpty ? null : product.image,
                  width: double.infinity,
                  height: 115,
                  fit: BoxFit.contain,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: Text(
                  _title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.textPrimary,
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
                        _brand,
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
                    if (_contenance.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Text(
                        _contenance,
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
                  ],
                ),
              ),
              const SizedBox(height: 8),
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
                    builder: (context) =>
                        ProductDetailBottomSheet(product: product),
                  ).then((quantity) {
                    if (quantity != null && context.mounted) {
                      context.read<CartBloc>().add(
                            CartProductAdded(
                              ProductEntity(
                                id: product.id,
                                productCode: product.productCode,
                                name: _title,
                                gamme: _brand,
                                unit: _contenance,
                                finalPrice: product.price,
                                imagePath: product.image.trim().isEmpty
                                    ? null
                                    : product.image,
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
