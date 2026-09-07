import 'package:my_madec/features/categories/data/category_local_assets.dart';
import 'package:my_madec/features/categories/data/datasources/catalog_remote_datasource.dart';
import 'package:my_madec/features/categories/data/mappers/category_mapper.dart';
import 'package:my_madec/features/categories/domain/category_not_found_exception.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/categories/domain/repositories/categories_repository.dart';
import 'package:my_madec/features/products/data/datasources/products_remote_datasource.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  CategoriesRepositoryImpl({
    required CatalogRemoteDataSource catalog,
    required ProductsRemoteDataSource products,
  })  : _catalog = catalog,
        _products = products;

  final CatalogRemoteDataSource _catalog;
  final ProductsRemoteDataSource _products;
  List<Map<String, dynamic>>? _treeCache;

  @override
  void seedTreeCache(List<Map<String, dynamic>> tree) {
    if (tree.isNotEmpty) _treeCache = tree;
  }

  void _invalidateTreeCache() => _treeCache = null;

  Future<List<Map<String, dynamic>>> _getTree({bool forceRefresh = false}) async {
    if (forceRefresh) _invalidateTreeCache();
    _treeCache ??= await _catalog.getCategoriesTree();
    return _treeCache!;
  }

  @override
  Future<List<CategoryEntity>> getCategories() async {
    final tree = await _getTree();
    return CategoryMapper.flattenTree(tree).map(_withLocalImage).toList();
  }

  @override
  Future<({
    CategoryEntity category,
    List<CategoryEntity> subcategories,
    List<ProductEntity> products,
  })> getCategoryDetail(int id) async {
    try {
      return await _loadCategoryDetail(id, await _getTree());
    } on CategoryNotFoundException {
      _invalidateTreeCache();
      return _loadCategoryDetail(id, await _getTree(forceRefresh: true));
    }
  }

  Future<({
    CategoryEntity category,
    List<CategoryEntity> subcategories,
    List<ProductEntity> products,
  })> _loadCategoryDetail(
    int id,
    List<Map<String, dynamic>> tree,
  ) async {
    final resolved = _resolveTreeNode(tree, id);
    if (resolved == null) {
      throw CategoryNotFoundException(id);
    }

    final rootNode = resolved.rootNode;
    final sousNode = resolved.sousNode;
    final parentId = resolved.parentId;

    final subcategories = _parseSubcategories(rootNode).map(_withLocalImage).toList();

    final category = _withLocalImage(
      sousNode != null
          ? CategoryMapper.fromSousCategorie(sousNode, parentId!)
          : CategoryMapper.fromTreeNode(rootNode),
    );

    final subNameToId = {for (final s in subcategories) s.name: s.id};
    final brands = <String>{};

    final products = await _loadProducts(
      categorie: rootNode['name'] as String?,
      sousCategorie: sousNode?['name'] as String?,
      subNameToId: subNameToId,
    );

    for (final product in products) {
      if (product.brand.isNotEmpty) {
        brands.add(product.brand);
      }
    }

    final categoryWithBrands = CategoryEntity(
      id: category.id,
      name: category.name,
      image: category.image,
      parentId: category.parentId,
      gamme: category.gamme,
      brands: brands.toList()..sort(),
      types: category.types.isNotEmpty
          ? category.types
          : subcategories.map((s) => s.name).toList(),
      sortOrder: category.sortOrder,
    );

    return (
      category: categoryWithBrands,
      subcategories: subcategories,
      products: products,
    );
  }

  _ResolvedTreeNode? _resolveTreeNode(List<Map<String, dynamic>> tree, int id) {
    for (final node in tree) {
      if (_nodeId(node) == id) {
        return _ResolvedTreeNode(rootNode: node);
      }
      for (final raw in node['sous_categories'] as List? ?? []) {
        if (raw is! Map<String, dynamic>) continue;
        if (_nodeId(raw) == id) {
          return _ResolvedTreeNode(
            rootNode: node,
            sousNode: raw,
            parentId: _nodeId(node),
          );
        }
      }
    }
    return null;
  }

  List<CategoryEntity> _parseSubcategories(Map<String, dynamic> rootNode) {
    final parentId = _nodeId(rootNode);
    final subs = (rootNode['sous_categories'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((raw) => CategoryMapper.fromSousCategorie(raw, parentId))
        .toList()
      ..sort((a, b) {
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        if (byOrder != 0) return byOrder;
        return a.name.compareTo(b.name);
      });
    return subs;
  }

  Future<List<ProductEntity>> _loadProducts({
    required String? categorie,
    required String? sousCategorie,
    required Map<String, int> subNameToId,
  }) async {
    try {
      final page = await _products.getMobileProducts(
        categorie: categorie,
        sousCategorie: sousCategorie,
        pageSize: 500,
      );

      final items = page.items.map((product) {
        final subId = product.sousCategorie != null
            ? subNameToId[product.sousCategorie]
            : null;
        return ProductEntity(
          id: product.id,
          productCode: product.productCode,
          name: product.name,
          description: product.description,
          unit: product.unit,
          gamme: product.gamme,
          famille: product.famille,
          sousFamille: product.sousFamille,
          categorie: product.categorie,
          sousCategorie: product.sousCategorie,
          typeProduit: product.typeProduit,
          societyCode: product.societyCode,
          basePrice: product.basePrice,
          discountRate: product.discountRate,
          finalPrice: product.finalPrice,
          imagePath: product.imagePath,
          isActive: product.isActive,
          subcategoryId: subId,
          sortOrder: product.sortOrder,
        );
      }).toList()
        ..sort((a, b) {
          final byOrder = a.sortOrder.compareTo(b.sortOrder);
          if (byOrder != 0) return byOrder;
          return a.name.compareTo(b.name);
        });
      return items;
    } catch (_) {
      return const [];
    }
  }

  int _nodeId(Map<String, dynamic> node) => (node['id'] as num).toInt();

  CategoryEntity _withLocalImage(CategoryEntity category) {
    return CategoryEntity(
      id: category.id,
      name: category.name,
      image: CategoryLocalAssets.resolveImage(category.image, category.name),
      parentId: category.parentId,
      gamme: category.gamme,
      brands: category.brands,
      types: category.types,
      sortOrder: category.sortOrder,
    );
  }
}

class _ResolvedTreeNode {
  const _ResolvedTreeNode({
    required this.rootNode,
    this.sousNode,
    this.parentId,
  });

  final Map<String, dynamic> rootNode;
  final Map<String, dynamic>? sousNode;
  final int? parentId;
}
