import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class ProductMapper {
  static const defaultImageAsset = 'assets/images/default_product.png';

  static ProductEntity fromJson(Map<String, dynamic> json) {
    return ProductEntity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      productCode: json['product_code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      unit: json['unit'] as String?,
      gamme: json['gamme'] as String?,
      famille: json['famille'] as String?,
      sousFamille: json['sous_famille'] as String?,
      categorie: json['categorie'] as String?,
      sousCategorie: json['sous_categorie'] as String?,
      typeProduit: json['type_produit'] as String?,
      societyCode: json['society_code'] as String?,
      basePrice: (json['base_price'] as num?)?.toDouble(),
      discountRate: (json['discount_rate'] as num?)?.toDouble() ?? 0,
      finalPrice: (json['final_price'] as num?)?.toDouble(),
      imagePath: json['image_path'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  static ProductEntity fromMobileJson(Map<String, dynamic> json) => fromJson(json);
}
