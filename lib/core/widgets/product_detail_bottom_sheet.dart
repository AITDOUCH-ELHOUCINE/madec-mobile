import 'package:flutter/material.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/product_detail_content.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class ProductDetailBottomSheet extends StatelessWidget {
  const ProductDetailBottomSheet({
    super.key,
    required this.product,
  });

  final MockProduct product;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      padding: const EdgeInsets.only(top: 40, left: 24, right: 24, bottom: 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SingleChildScrollView(
        child: ProductDetailContent(
          product: product,
          showCloseButton: true,
          onAddToCart: (quantity) => Navigator.pop(context, quantity),
        ),
      ),
    );
  }
}
