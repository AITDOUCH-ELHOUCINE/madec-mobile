import 'package:my_madec/core/network/paginated_response.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

abstract class ProductsRepository {
  Future<PaginatedResponse<ProductEntity>> getMobileProducts({
    int page = 1,
    int pageSize = 20,
    String? categorie,
    String? sousCategorie,
    String? societyCode,
    String? search,
    bool? hasDiscount,
    bool? isLiquidation,
    double? priceMin,
    double? priceMax,
  });

  Future<PaginatedResponse<ProductEntity>> getProducts({
    int page = 1,
    int pageSize = 20,
    String? gamme,
    String? famille,
    String? sousFamille,
  });

  Future<PaginatedResponse<ProductEntity>> searchProducts({
    required String query,
    int page = 1,
    int pageSize = 20,
  });

  Future<List<String>> getGammes();
  Future<List<String>> getFamilles();
  Future<List<String>> getSousFamilles();
  Future<ProductEntity> getProductById(int id);
  Future<ProductEntity> getProductByCode(String code);
}
