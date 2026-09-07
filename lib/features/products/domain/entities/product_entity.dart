import 'package:my_madec/core/config/app_config.dart';

class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.productCode,
    required this.name,
    this.description,
    this.unit,
    this.gamme,
    this.famille,
    this.sousFamille,
    this.categorie,
    this.sousCategorie,
    this.typeProduit,
    this.societyCode,
    this.basePrice,
    this.discountRate = 0,
    this.finalPrice,
    this.imagePath,
    this.isActive = true,
    this.subcategoryId,
    this.sortOrder = 0,
  });

  final int id;
  final String productCode;
  final String name;
  final String? description;
  final String? unit;
  /// Doubles as the brand ("IDEAL", "STAR") for Figma-imported products —
  /// read on mobile via [brand] below — while still carrying the ERP
  /// "Alimentaire" / "Non alimentaire" meaning for ERP-synced products.
  final String? gamme;
  /// `famille` / `sousFamille` are ERP-only and must never be read on mobile
  /// for display or filtering.
  final String? famille;
  final String? sousFamille;
  final String? categorie;
  final String? sousCategorie;
  /// Client-facing product type (e.g. "Flan", "Mayonnaise").
  final String? typeProduit;
  final String? societyCode;
  final double? basePrice;
  final double discountRate;
  final double? finalPrice;
  final String? imagePath;
  final bool isActive;
  final int? subcategoryId;
  final int sortOrder;

  // UI compatibility getters
  String get title => name;
  String get brand => gamme ?? societyCode ?? '';
  double get price => finalPrice ?? basePrice ?? 0;
  double? get promoPrice => discountRate > 0 ? price : null;
  String get contenance => unit ?? '';
  String? get image => imagePath;
  String get reference => productCode;
  String? get imageUrl => AppConfig.resolveMediaUrl(imagePath);
}
