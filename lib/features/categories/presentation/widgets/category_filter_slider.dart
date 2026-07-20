import 'package:flutter/material.dart';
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

  ImageProvider _categoryImage(String image) {
    if (image.startsWith('http')) return NetworkImage(image);
    if (image.startsWith('assets/')) return AssetImage(image);
    return AssetImage('assets/images/$image');
  }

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
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0x5100578F)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        image: cat.image.isNotEmpty
                            ? DecorationImage(
                                image: _categoryImage(cat.image),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: cat.image.isEmpty
                          ? Icon(
                              Icons.grid_view_rounded,
                              color: isSelected
                                  ? const Color(0xFF00578F)
                                  : const Color(0xFFAEBCC4),
                              size: 28,
                            )
                          : null,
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
