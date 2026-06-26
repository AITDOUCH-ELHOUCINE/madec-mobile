import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

abstract class CategoriesRepository {
  /// Pre-fill category tree from dashboard `mobile_catalog` (avoids extra API call).
  void seedTreeCache(List<Map<String, dynamic>> tree);

  Future<List<CategoryEntity>> getCategories();
  Future<({
    CategoryEntity category,
    List<CategoryEntity> subcategories,
    List<ProductEntity> products,
  })> getCategoryDetail(int id);
}
