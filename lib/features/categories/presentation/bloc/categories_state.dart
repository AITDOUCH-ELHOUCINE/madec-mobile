import 'package:equatable/equatable.dart';
import 'package:my_madec/features/categories/domain/category_display_order.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class CategoriesState extends Equatable {
  const CategoriesState({
    this.isLoading = false,
    this.errorMessage,
    this.categories = const [],
    this.selectedCategory,
    this.subcategories = const [],
    this.categoryProducts = const [],
  });

  final bool isLoading;
  final String? errorMessage;
  final List<CategoryEntity> categories;
  final CategoryEntity? selectedCategory;
  final List<CategoryEntity> subcategories;
  final List<ProductEntity> categoryProducts;

  List<CategoryEntity> get rootCategories =>
      CategoryDisplayOrder.sortRoots(categories);

  /// Top-level categories from API (`/products/gammes`), excluding mock entries.
  List<CategoryEntity> get apiCategories =>
      categories.where((c) => c.gamme != null && c.gamme!.isNotEmpty).toList();

  CategoriesState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<CategoryEntity>? categories,
    CategoryEntity? selectedCategory,
    List<CategoryEntity>? subcategories,
    List<ProductEntity>? categoryProducts,
  }) {
    return CategoriesState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      subcategories: subcategories ?? this.subcategories,
      categoryProducts: categoryProducts ?? this.categoryProducts,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        errorMessage,
        categories,
        selectedCategory,
        subcategories,
        categoryProducts,
      ];
}
