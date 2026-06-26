import 'package:flutter/material.dart';
import 'package:my_madec/features/promotions/presentation/widgets/promo_card_item.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Horizontal product row — Figma accueil: 2 cartes visibles, gap 16, hauteur 310.
class HomeProductCarousel extends StatelessWidget {
  const HomeProductCarousel({
    required this.products,
    this.cardHeight = 310,
    this.discountBadgeFormat = DiscountBadgeFormat.percentage,
    this.showNewBadge = false,
    super.key,
  });

  final List<MockProduct> products;
  final double cardHeight;
  final DiscountBadgeFormat discountBadgeFormat;
  final bool showNewBadge;

  static const _horizontalPadding = 16.0;
  static const _cardGap = 16.0;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth =
        (screenWidth - _horizontalPadding * 2 - _cardGap) / 2;

    return SizedBox(
      height: cardHeight,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: _cardGap),
        itemBuilder: (context, index) {
          return SizedBox(
            width: cardWidth,
            height: cardHeight,
            child: PromoCardItem(
              product: products[index],
              discountBadgeFormat: discountBadgeFormat,
              showNewBadge: showNewBadge,
            ),
          );
        },
      ),
    );
  }
}
