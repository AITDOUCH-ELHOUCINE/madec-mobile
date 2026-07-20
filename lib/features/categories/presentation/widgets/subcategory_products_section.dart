import 'package:flutter/material.dart';
import '../../../../../shared/mock/models/store_mock_models.dart';
import 'product_card_item.dart';

class SubcategoryProductsSection extends StatelessWidget {
  const SubcategoryProductsSection({
    super.key,
    required this.subcategory,
    required this.products,
    required this.onViewMore,
    this.showViewMore = true,
  });

  final MockCategory subcategory;
  final List<MockProduct> products;
  final VoidCallback? onViewMore;
  final bool showViewMore;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final previewProducts = products.take(4).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    subcategory.name,
                    style: const TextStyle(
                      color: Color(0xFF1E1E1E),
                      fontSize: 20,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (showViewMore && products.length > 4 && onViewMore != null)
                  GestureDetector(
                    onTap: onViewMore,
                    behavior: HitTestBehavior.opaque,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Voir plus',
                          style: TextStyle(
                            color: Color(0xFF00578F),
                            fontSize: 14,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.40,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 10,
                          color: Color(0xFF00578F),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: previewProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: ProductCardItem.cardHeight,
              ),
              itemBuilder: (context, index) {
                return ProductCardItem(product: previewProducts[index]);
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
