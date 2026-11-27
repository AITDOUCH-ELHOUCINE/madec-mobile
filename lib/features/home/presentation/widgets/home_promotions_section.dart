import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/home/presentation/widgets/home_product_card_item.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Figma Frame1171275037 — section « Promotions » accueil (données admin/API).
class HomePromotionsSection extends StatelessWidget {
  const HomePromotionsSection({super.key, required this.products});

  final List<MockProduct> products;

  static const _cardGap = 16.0;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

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
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: _cardGap),
            itemBuilder: (context, index) {
              return HomeProductCardItem(
                product: products[index],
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
