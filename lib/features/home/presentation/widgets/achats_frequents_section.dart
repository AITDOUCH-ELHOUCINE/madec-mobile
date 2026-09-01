import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/home/presentation/widgets/home_product_card_item.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Figma Frame1171275035 — section statique « Achats fréquents » accueil.
class AchatsFrequentsSection extends StatelessWidget {
  const AchatsFrequentsSection({super.key});

  static const _cardGap = 16.0;

  static const _staticProducts = [
    MockProduct(
      id: 9001,
      productCode: 'GRETA-OLIVE-OREGANO',
      title: 'GRETA OLIVE & OREGANO',
      brand: 'Greta',
      price: 50.65,
      contenance: '30 g',
      subcategoryId: 0,
      image: 'assets/images/greta_olive_oregano.png',
    ),
    MockProduct(
      id: 9002,
      productCode: 'NOOCO-CHOC0-LAIT',
      title: 'NOOCO CHOC0 LAIT *10U',
      brand: 'Nooco',
      price: 50.65,
      contenance: '95 g',
      subcategoryId: 0,
      image: 'assets/images/nooco_choco_lait_10u.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.s.get('home_frequent_purchases'),
          onSeeAll: () => context.push('/catalogue'),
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
              return HomeProductCardItem(product: _staticProducts[index]);
            },
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
