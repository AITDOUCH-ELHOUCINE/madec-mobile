import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';

class CatalogRemoteDataSource {
  const CatalogRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> getCategoriesTree() async {
    final response = await _dio.get(ApiEndpoints.catalogCategoriesTree);
    return (response.data as List)
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getSocietes() async {
    final response = await _dio.get(ApiEndpoints.catalogSocietes);
    return (response.data as List)
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }
}
