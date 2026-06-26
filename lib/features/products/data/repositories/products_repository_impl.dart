import 'package:my_madec/core/network/paginated_response.dart';
import 'package:my_madec/features/products/data/datasources/products_remote_datasource.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/features/products/domain/repositories/products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl({required ProductsRemoteDataSource remote}) : _remote = remote;
  final ProductsRemoteDataSource _remote;

  @override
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
  }) =>
      _remote.getMobileProducts(
        page: page,
        pageSize: pageSize,
        categorie: categorie,
        sousCategorie: sousCategorie,
        societyCode: societyCode,
        search: search,
        hasDiscount: hasDiscount,
        isLiquidation: isLiquidation,
        priceMin: priceMin,
        priceMax: priceMax,
      );

  @override
  Future<PaginatedResponse<ProductEntity>> getProducts({
    int page = 1,
    int pageSize = 20,
    String? gamme,
    String? famille,
    String? sousFamille,
  }) =>
      _remote.getProducts(
        page: page,
        pageSize: pageSize,
        gamme: gamme,
        famille: famille,
        sousFamille: sousFamille,
      );

  @override
  Future<PaginatedResponse<ProductEntity>> searchProducts({
    required String query,
    int page = 1,
    int pageSize = 20,
  }) =>
      _remote.searchProducts(query: query, page: page, pageSize: pageSize);

  @override
  Future<List<String>> getGammes() => _remote.getGammes();

  @override
  Future<List<String>> getFamilles() => _remote.getFamilles();

  @override
  Future<List<String>> getSousFamilles() => _remote.getSousFamilles();

  @override
  Future<ProductEntity> getProductById(int id) => _remote.getById(id);

  @override
  Future<ProductEntity> getProductByCode(String code) => _remote.getByCode(code);
}
