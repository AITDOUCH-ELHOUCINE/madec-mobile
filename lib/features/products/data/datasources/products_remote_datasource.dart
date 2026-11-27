import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';
import 'package:my_madec/core/network/paginated_response.dart';
import 'package:my_madec/features/products/data/mappers/product_mapper.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class ProductsRemoteDataSource {
  const ProductsRemoteDataSource(this._dio);
  final Dio _dio;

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
  }) async {
    final response = await _dio.get(
      ApiEndpoints.productsMobile,
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        'is_active': true,
        if (categorie != null) 'categorie': categorie,
        if (sousCategorie != null) 'sous_categorie': sousCategorie,
        if (societyCode != null) 'society_code': societyCode,
        if (search != null) 'search': search,
        if (hasDiscount != null) 'has_discount': hasDiscount,
        if (isLiquidation != null) 'is_liquidation': isLiquidation,
        if (priceMin != null) 'price_min': priceMin,
        if (priceMax != null) 'price_max': priceMax,
      },
    );
    final pageData = PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      ProductMapper.fromMobileJson,
    );
    // Mobile: actifs + catégorie & sous-catégorie obligatoires.
    final visible =
        pageData.items.where(ProductMapper.isVisibleOnMobile).toList();
    return PaginatedResponse(
      items: visible,
      total: visible.length,
      page: pageData.page,
      pageSize: pageData.pageSize,
      pages: pageData.pages,
    );
  }

  Future<PaginatedResponse<ProductEntity>> getProducts({
    int page = 1,
    int pageSize = 20,
    String? gamme,
    String? famille,
    String? sousFamille,
    String? societyCode,
    bool? hasDiscount,
    double? priceMin,
    double? priceMax,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.products,
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (gamme != null) 'gamme': gamme,
        if (famille != null) 'famille': famille,
        if (sousFamille != null) 'sous_famille': sousFamille,
        if (societyCode != null) 'society_code': societyCode,
        if (hasDiscount != null) 'has_discount': hasDiscount,
        if (priceMin != null) 'price_min': priceMin,
        if (priceMax != null) 'price_max': priceMax,
        'is_active': true,
      },
    );
    return PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      ProductMapper.fromJson,
    );
  }

  Future<PaginatedResponse<ProductEntity>> searchProducts({
    required String query,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.productsMobile,
      queryParameters: {
        'search': query,
        'page': page,
        'page_size': pageSize,
        'is_active': true,
      },
    );
    final pageData = PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      ProductMapper.fromMobileJson,
    );
    final visible =
        pageData.items.where(ProductMapper.isVisibleOnMobile).toList();
    return PaginatedResponse(
      items: visible,
      total: visible.length,
      page: pageData.page,
      pageSize: pageData.pageSize,
      pages: pageData.pages,
    );
  }

  Future<List<String>> getGammes() async {
    final response = await _dio.get(ApiEndpoints.productsGammes);
    return (response.data as List).map((e) => e.toString()).toList();
  }

  Future<List<String>> getFamilles() async {
    final response = await _dio.get(ApiEndpoints.productsFamilles);
    return (response.data as List).map((e) => e.toString()).toList();
  }

  Future<List<String>> getSousFamilles() async {
    final response = await _dio.get(ApiEndpoints.productsSousFamilles);
    return (response.data as List).map((e) => e.toString()).toList();
  }

  Future<ProductEntity> getById(int id) async {
    final response = await _dio.get('${ApiEndpoints.products}/$id');
    final product =
        ProductMapper.fromJson(response.data as Map<String, dynamic>);
    if (!ProductMapper.isVisibleOnMobile(product)) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message: 'Product not visible on mobile catalogue',
      );
    }
    return product;
  }

  Future<ProductEntity> getByCode(String productCode) async {
    final response =
        await _dio.get('${ApiEndpoints.products}/by-code/$productCode');
    final product =
        ProductMapper.fromJson(response.data as Map<String, dynamic>);
    if (!ProductMapper.isVisibleOnMobile(product)) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message: 'Product not visible on mobile catalogue',
      );
    }
    return product;
  }
}
