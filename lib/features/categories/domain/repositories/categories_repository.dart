import 'package:my_madec/features/categories/domain/catalog_scope.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

abstract class CategoriesRepository {
  /// Pre-fill category tree from dashboard `mobile_catalog` (avoids extra API call).
  void seedTreeCache(List<Map<String, dynamic>> tree);

  Future<List<CategoryEntity>> getCategories();

  /// Loads a catalog node and its products.
  ///
  /// [scope] disambiguates colliding backend IDs:
  /// - [CatalogScope.root] (default): match a top-level category only
  /// - [CatalogScope.sous]: match a sous-catégorie (optionally under [parentRootId])
  Future<({
    CategoryEntity category,
    List<CategoryEntity> subcategories,
    List<ProductEntity> products,
  })> getCategoryDetail(
    int id, {
    CatalogScope scope = CatalogScope.root,
    int? parentRootId,
  });
}
