import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/home/presentation/widgets/home_product_carousel.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/features/promotions/presentation/widgets/promo_card_item.dart';
import 'package:my_madec/shared/adapters/category_ui_adapter.dart';

class PromotionsSection extends StatelessWidget {
  const PromotionsSection({required this.products, super.key});

  final List<ProductEntity> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.s.get('home_promotions'),
          onSeeAll: () => context.push('/promotions'),
        ),
        HomeProductCarousel(
          products: products.map(toMockProduct).toList(),
          discountBadgeFormat: DiscountBadgeFormat.amountDh,
        ),
      ],
    );
  }
}
