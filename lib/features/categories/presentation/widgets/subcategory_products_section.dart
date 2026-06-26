import 'package:flutter/material.dart';
import '../../../../../shared/mock/models/store_mock_models.dart';
import 'product_card_item.dart';

class SubcategoryProductsSection extends StatelessWidget {
  final MockCategory subcategory;
  final List<MockProduct> products;
  final VoidCallback onViewMore;

  const SubcategoryProductsSection({
    super.key,
    required this.subcategory,
    required this.products,
    required this.onViewMore,
  });

  @override
  Widget build(BuildContext context) {
    // Determine how many products to show in the preview slider
    final previewProducts = products.take(6).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header (Title & Voir plus)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onViewMore,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Voir plus',
                        style: TextStyle(
                          color: Color(0xFF00578F),
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.40,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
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
          const SizedBox(height: 16),
          // Horizontal Slider for Products
          SizedBox(
            height: 320, // Increased to fit the new full width button layout (height ~298px minimum)
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: previewProducts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                return ProductCardItem(
                  product: previewProducts[index],
                  width: 183, // Consistent width matching Figma
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
