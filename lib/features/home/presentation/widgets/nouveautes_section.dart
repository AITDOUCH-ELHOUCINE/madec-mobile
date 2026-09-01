import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/home/presentation/widgets/home_product_card_item.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Figma Frame1171275036 — section « Nouveautés » accueil.
///
/// Static content (Figma mockup only, not backend-driven) — same pattern as
/// [AchatsFrequentsSection].
class NouveautesSection extends StatelessWidget {
  const NouveautesSection({super.key});

  static const _cardGap = 16.0;

  static const _staticProducts = [
    MockProduct(
      id: 9201,
      productCode: 'OZMO-BURGER-3-HANGER-24PCS',
      title: 'OZMO BURGER 3 HANGER 24PCS',
      brand: 'Ozmo',
      price: 50.65,
      contenance: '40 g',
      subcategoryId: 0,
      image: 'assets/images/ozmo_burger_3_hanger_24pcs.png',
    ),
    MockProduct(
      id: 9202,
      productCode: 'AMADA-PIA-RASPBERRY-100G',
      title: 'AMADA PIA RASPBERRY 100G',
      brand: 'Amada',
      price: 50.65,
      contenance: '100 g',
      subcategoryId: 0,
      image: 'assets/images/amada_pia_raspberry_100g.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.s.get('home_new_arrivals'),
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
              return HomeProductCardItem(
                product: _staticProducts[index],
                showNewBadge: true,
              );
            },
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
