import 'package:flutter/material.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';

class CategorySubcategoryTabs extends StatelessWidget {
  const CategorySubcategoryTabs({
    super.key,
    required this.subcategories,
    required this.selectedSubcategoryId,
    required this.onSelected,
  });

  final List<CategoryEntity> subcategories;
  final int? selectedSubcategoryId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (subcategories.isEmpty) return const SizedBox.shrink();

    final tabs = <({String label, int? id})>[
      (label: 'Tous les produits', id: null),
      ...subcategories.map((s) => (label: s.name, id: s.id)),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8F8F8),
          border: Border(
            bottom: BorderSide(color: Color(0xFFEFF1F5)),
          ),
        ),
        height: 48,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: tabs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (context, index) {
            final tab = tabs[index];
            final isSelected = selectedSubcategoryId == tab.id;

            return GestureDetector(
              onTap: () => onSelected(tab.id),
              child: Container(
                alignment: Alignment.center,
                decoration: isSelected
                    ? const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 3,
                            color: Color(0xFF00578F),
                          ),
                        ),
                      )
                    : null,
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  tab.label,
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFF00578F)
                        : const Color(0xFFADBCC3),
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    height: isSelected ? 1.14 : 1.43,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
