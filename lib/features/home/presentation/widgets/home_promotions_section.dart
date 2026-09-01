import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/home/presentation/widgets/home_product_card_item.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Figma Frame1171275037 — section « Promotions » accueil.
///
/// Static content (Figma mockup only, not backend-driven) — same pattern as
/// [AchatsFrequentsSection].
class HomePromotionsSection extends StatelessWidget {
  const HomePromotionsSection({super.key});

  static const _cardGap = 16.0;

  static const _staticProducts = [
    MockProduct(
      id: 9101,
      productCode: 'AMADA-MOOD',
      title: 'AMADA MOOD',
      brand: 'Amada',
      price: 50.65,
      basePrice: 52.71,
      contenance: '135 g',
      subcategoryId: 0,
      image: 'assets/images/amada_mood.png',
    ),
    MockProduct(
      id: 9102,
      productCode: 'AMADA-MOOD-CARAMEL-MACCHIATO',
      title: 'AMADA MOOD CARAMEL MACCHIATO',
      brand: 'Amada',
      price: 50.65,
      basePrice: 52.71,
      contenance: '135 g',
      subcategoryId: 0,
      image: 'assets/images/amada_mood_caramel_macchiato.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.s.get('home_promotions'),
          onSeeAll: () => context.push('/promotions'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        ),
        SizedBox(
          height: HomeProductCardItem.cardHeight,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _staticProducts.length,
            separatorBuilder: (_, __) => const SizedBox(width: _cardGap),
            itemBuilder: (context, index) {
              return HomeProductCardItem(
                product: _staticProducts[index],
                showDiscountBadge: true,
              );
            },
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
