import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_image.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Figma Frame1171275034 — icônes 60×60 + libellé bleu centré.
class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key, this.categories = const []});

  final List<MockCategory> categories;

  static const _itemWidth = 87.0;
  static const _thumbSize = 60.0;
  static const _placeholderTint = Color(0x5100578F);

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.s.get('home_categories'),
          onSeeAll: () => context.go('/catalogue'),
        ),
        SizedBox(
          height: 118,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _CategoryChip(
                category: categories[index],
                onTap: () => context.push(
                  '/catalogue/categories/${categories[index].id}',
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.onTap,
  });

  final MockCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = category.image;
    final hasImage = image.isNotEmpty;
    final labelStyle = _labelStyle(category.name);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: CategoriesSection._itemWidth,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: CategoriesSection._thumbSize,
                  height: CategoriesSection._thumbSize,
                  child: hasImage
                      ? Image(
                          image: CategoryGridImage.resolve(image),
                          fit: BoxFit.cover,
                        )
                      : const ColoredBox(
                          color: CategoriesSection._placeholderTint,
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static TextStyle _labelStyle(String name) {
    final compact = name.length > 14 || name.contains('\n');
    if (compact) {
      return const TextStyle(
        color: AppColors.primary,
        fontSize: 10,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        height: 1.20,
      );
    }
    return const TextStyle(
      color: AppColors.primary,
      fontSize: 12,
      fontFamily: 'Inter',
      fontWeight: FontWeight.w600,
      height: 1.33,
    );
  }
}
