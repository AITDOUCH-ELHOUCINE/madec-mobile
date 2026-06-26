import 'package:my_madec/features/categories/data/datasources/catalog_remote_datasource.dart';

abstract class BrandsRepository {
  Future<List<({int id, String code, String label})>> getBrands();
}

class BrandsRepositoryImpl implements BrandsRepository {
  BrandsRepositoryImpl({required CatalogRemoteDataSource catalog})
      : _catalog = catalog;

  final CatalogRemoteDataSource _catalog;

  @override
  Future<List<({int id, String code, String label})>> getBrands() async {
    final rows = await _catalog.getSocietes();
    return rows
        .where((row) => row['is_active'] as bool? ?? true)
        .map(
          (row) => (
            id: (row['id'] as num).toInt(),
            code: row['code'] as String? ?? '',
            label: row['label'] as String? ?? '',
          ),
        )
        .toList();
  }
}
