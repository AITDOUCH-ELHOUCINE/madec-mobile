import 'package:my_madec/features/categories/domain/entities/category_entity.dart';

/// Ordre d'affichage du catalogue mobile.
/// Les racines suivent [CategoryEntity.sortOrder] (admin / backend).
/// Liquidations & Promotions restent des tuiles UI hors catalogue.
abstract final class CategoryDisplayOrder {
  static const catalogTrailingTiles = [
    'Liquidations',
    'Promotions',
  ];

  static const _excludedRootNames = {
    'liquidations',
    'promotions',
  };

  static List<CategoryEntity> sortRoots(List<CategoryEntity> categories) {
    final roots = categories
        .where((c) => c.isRoot && !_isExcluded(c.name))
        .toList()
      ..sort(_compareBySortOrder);
    return roots;
  }

  static int _compareBySortOrder(CategoryEntity a, CategoryEntity b) {
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    if (byOrder != 0) return byOrder;
    return a.name.compareTo(b.name);
  }

  static bool _isExcluded(String name) =>
      _excludedRootNames.contains(_normalize(name));

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('ù', 'u')
        .replaceAll('ô', 'o')
        .replaceAll('ï', 'i')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'\s*&\s*'), ' & ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
