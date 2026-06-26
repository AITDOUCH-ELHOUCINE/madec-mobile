import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/features/categories/data/category_local_assets.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';

class CategoryMapper {
  static const defaultImageAsset = 'assets/images/default_image.png';

  /// Maps API gamme (top-level category) to [CategoryEntity].
  static CategoryEntity fromGamme(String gamme) {
    return CategoryEntity(
      id: gamme.hashCode.abs(),
      name: gamme,
      gamme: gamme,
    );
  }

  static CategoryEntity fromTreeNode(Map<String, dynamic> json) {
    final imagePath = json['image_path'] as String?;
    final subs = json['sous_categories'] as List? ?? [];
    return CategoryEntity(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      image: _resolveImage(imagePath, json['name'] as String? ?? ''),
      parentId: null,
      types: subs
          .map((s) => (s as Map<String, dynamic>)['name'] as String? ?? '')
          .where((n) => n.isNotEmpty)
          .toList(),
    );
  }

  static CategoryEntity fromSousCategorie(
    Map<String, dynamic> json,
    int parentId,
  ) {
    return CategoryEntity(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      parentId: parentId,
      types: [json['name'] as String? ?? ''],
    );
  }

  static List<CategoryEntity> flattenTree(List<Map<String, dynamic>> tree) {
    final result = <CategoryEntity>[];
    for (final node in tree) {
      result.add(fromTreeNode(node));
      final parentId = (node['id'] as num).toInt();
      for (final raw in node['sous_categories'] as List? ?? []) {
        result.add(fromSousCategorie(raw as Map<String, dynamic>, parentId));
      }
    }
    return result;
  }

  static String? _resolveImage(String? path, String name) {
    final local = CategoryLocalAssets.resolveImage(null, name);
    if (path == null || path.isEmpty) {
      return local ?? defaultImageAsset;
    }
    final resolved = AppConfig.resolveMediaUrl(path);
    if (resolved.isNotEmpty) return resolved;
    return local ?? defaultImageAsset;
  }
}
