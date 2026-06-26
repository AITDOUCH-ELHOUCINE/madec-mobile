import 'package:flutter/material.dart';
import '../../../../../shared/mock/models/store_mock_models.dart';
import 'product_card_item.dart';

class CategoryProductsGrid extends StatelessWidget {
  final List<MockProduct> products;

  const CategoryProductsGrid({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Aucun produit trouvé',
            style: TextStyle(
              color: Color(0xFFAEBCC4),
              fontSize: 14,
              fontFamily: 'Inter',
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(), // Since it will be inside a CustomScrollView or ListView
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        mainAxisExtent: 320, // Match the height of SubcategoryProductsSection sliders
      ),
      itemBuilder: (context, index) {
        return ProductCardItem(
          product: products[index],
          width: null, // Let grid constraint dictate width 
        );
      },
    );
  }
}
