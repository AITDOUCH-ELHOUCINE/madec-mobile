import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class ProductMapper {
  static const defaultImageAsset = 'assets/images/default_product.png';

  static ProductEntity fromJson(Map<String, dynamic> json) {
    final categorie = (json['categorie'] as String?)?.trim();
    final sousCategorie = (json['sous_categorie'] as String?)?.trim();
    return ProductEntity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      productCode: json['product_code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      unit: json['unit'] as String?,
      gamme: json['gamme'] as String?,
      famille: json['famille'] as String?,
      sousFamille: json['sous_famille'] as String?,
      categorie: (categorie == null || categorie.isEmpty) ? null : categorie,
      sousCategorie:
          (sousCategorie == null || sousCategorie.isEmpty) ? null : sousCategorie,
      typeProduit: json['type_produit'] as String?,
      societyCode: json['society_code'] as String?,
      basePrice: (json['base_price'] as num?)?.toDouble(),
      discountRate: (json['discount_rate'] as num?)?.toDouble() ?? 0,
      finalPrice: (json['final_price'] as num?)?.toDouble(),
      imagePath: json['image_path'] as String? ?? json['image'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      subcategoryId: (json['subcategory_id'] as num?)?.toInt() ??
          (json['sous_categorie_id'] as num?)?.toInt() ??
          (json['category_id'] as num?)?.toInt(),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  /// Mobile: uniquement actifs avec catégorie ET sous-catégorie renseignées.
  /// Même règle pour catalogue, search et by-code.
  static bool isVisibleOnMobile(ProductEntity product) {
    if (!product.isActive) return false;
    final hasCat =
        product.categorie != null && product.categorie!.trim().isNotEmpty;
    final hasSousName = product.sousCategorie != null &&
        product.sousCategorie!.trim().isNotEmpty;
    final hasSousId = product.subcategoryId != null;
    return hasCat && (hasSousName || hasSousId);
  }

  static ProductEntity fromMobileJson(Map<String, dynamic> json) => fromJson(json);
}
