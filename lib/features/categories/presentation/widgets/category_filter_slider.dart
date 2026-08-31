import 'package:flutter/material.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_image.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class CategoryFilterSlider extends StatelessWidget {
  const CategoryFilterSlider({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  final List<MockCategory> categories;
  final int selectedCategoryId;
  final ValueChanged<MockCategory> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return Container(
      color: const Color(0xFFF8F8F8),
      height: 125,
      width: double.infinity,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat.id == selectedCategoryId;

          return GestureDetector(
            onTap: () => onCategorySelected(cat),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 87,
                padding: const EdgeInsets.only(top: 8, bottom: 2),
                decoration: isSelected
                    ? const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(width: 2, color: Color(0xFF00578F)),
                        ),
                      )
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CategoryGridImage.build(
                            image: cat.image.isNotEmpty ? cat.image : null,
                            fit: BoxFit.cover,
                            width: 60,
                            height: 60,
                          ),
                          if (isSelected)
                            const ColoredBox(color: Color(0x5100578F)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 28,
                      child: Text(
                        cat.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF00578F),
                          fontSize: 10,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          height: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
