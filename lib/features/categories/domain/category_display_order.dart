import 'package:my_madec/features/categories/domain/entities/category_entity.dart';

/// Ordre d'affichage du catalogue mobile (grille 3 colonnes) :
/// Epicerie → … → Monde du bébé → Liquidations → Promotions.
abstract final class CategoryDisplayOrder {
  static const catalogRootOrder = [
    'Epicerie',
    'Boulangerie',
    'Biscuiterie, Confiserie & Snacks',
    'Charcuterie',
    'Fromagerie & crémerie',
    'Petit déjeuner',
    'Poissonnerie',
    'Entretien & Nettoyage',
    'Hygiène & Beauté',
    'Monde du bébé',
  ];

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
        .toList();

    final rootsByKey = <String, CategoryEntity>{
      for (final c in roots) _normalize(c.name): c,
    };

    final ordered = <CategoryEntity>[];
    final usedIds = <int>{};

    for (final name in catalogRootOrder) {
      final cat = rootsByKey[_normalize(name)];
      if (cat != null) {
        ordered.add(cat);
        usedIds.add(cat.id);
      }
    }

    final remaining = roots.where((c) => !usedIds.contains(c.id)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    ordered.addAll(remaining);

    return ordered;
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
