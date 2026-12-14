import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

MockCategory toMockCategory(CategoryEntity entity) {
  return MockCategory(
    id: entity.id,
    name: entity.name,
    image: entity.image ?? '',
    parentId: entity.parentId,
    brands: entity.brands,
    types: entity.types,
  );
}

MockProduct toMockProduct(ProductEntity entity) {
  final image = entity.imageUrl?.isNotEmpty == true
      ? entity.imageUrl!
      : (entity.imagePath ?? '');
  return MockProduct(
    id: entity.id,
    productCode: entity.productCode,
    title: entity.title,
    brand: entity.brand,
    price: entity.price,
    contenance: entity.contenance,
    subcategoryId: entity.subcategoryId ?? 0,
    image: image,
    discountRate: entity.discountRate,
    basePrice: entity.basePrice,
    description: entity.description,
  );
}
