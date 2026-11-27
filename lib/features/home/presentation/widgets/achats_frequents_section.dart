import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/home/presentation/widgets/home_product_card_item.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Figma Frame1171275035 — section « Achats fréquents » accueil (données admin/API).
class AchatsFrequentsSection extends StatelessWidget {
  const AchatsFrequentsSection({super.key, required this.products});

  final List<MockProduct> products;

  static const _cardGap = 16.0;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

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
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: _cardGap),
            itemBuilder: (context, index) {
              return HomeProductCardItem(product: products[index]);
            },
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
