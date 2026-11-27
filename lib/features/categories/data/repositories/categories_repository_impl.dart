import 'package:flutter/foundation.dart';
import 'package:my_madec/features/categories/data/category_local_assets.dart';
import 'package:my_madec/features/categories/data/datasources/catalog_remote_datasource.dart';
import 'package:my_madec/features/categories/data/mappers/category_mapper.dart';
import 'package:my_madec/features/categories/domain/catalog_scope.dart';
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
  })> getCategoryDetail(
    int id, {
    CatalogScope scope = CatalogScope.root,
    int? parentRootId,
  }) async {
    try {
      return await _loadCategoryDetail(
        id,
        await _getTree(),
        scope: scope,
        parentRootId: parentRootId,
      );
    } on CategoryNotFoundException {
      _invalidateTreeCache();
      return _loadCategoryDetail(
        id,
        await _getTree(forceRefresh: true),
        scope: scope,
        parentRootId: parentRootId,
      );
    }
  }

  Future<({
    CategoryEntity category,
    List<CategoryEntity> subcategories,
    List<ProductEntity> products,
  })> _loadCategoryDetail(
    int id,
    List<Map<String, dynamic>> tree, {
    required CatalogScope scope,
    int? parentRootId,
  }) async {
    final resolved = _resolveTreeNode(
      tree,
      id,
      scope: scope,
      parentRootId: parentRootId,
    );
    if (resolved == null) {
      throw CategoryNotFoundException(id);
    }

    final rootNode = resolved.rootNode;
    final sousNode = resolved.sousNode;
    final parentId = resolved.parentId;

    // Subcategories always come from the root (tabs under the category).
    final subcategories =
        _parseSubcategories(rootNode).map(_withLocalImage).toList();

    final category = _withLocalImage(
      sousNode != null
          ? CategoryMapper.fromSousCategorie(sousNode, parentId!)
          : CategoryMapper.fromTreeNode(rootNode),
    );

    final subNameToId = {
      for (final s in subcategories) s.name.trim().toLowerCase(): s.id,
    };
    final brands = <String>{};

    final products = await _loadProducts(
      categorie: rootNode['name'] as String?,
      // Root open = whole category. Sous scope = that sous only.
      sousCategorie:
          scope == CatalogScope.sous ? (sousNode?['name'] as String?) : null,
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

  _ResolvedTreeNode? _resolveTreeNode(
    List<Map<String, dynamic>> tree,
    int id, {
    required CatalogScope scope,
    int? parentRootId,
  }) {
    if (scope == CatalogScope.root) {
      for (final node in tree) {
        if (_nodeId(node) == id) {
          return _ResolvedTreeNode(rootNode: node);
        }
      }
      return null;
    }

    // Sous scope: only match sous-categories (never a root with the same id).
    for (final node in tree) {
      final rootId = _nodeId(node);
      if (parentRootId != null && rootId != parentRootId) continue;
      for (final raw in node['sous_categories'] as List? ?? []) {
        if (raw is! Map<String, dynamic>) continue;
        if (_nodeId(raw) == id) {
          return _ResolvedTreeNode(
            rootNode: node,
            sousNode: raw,
            parentId: rootId,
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

  /// Backend OpenAPI: `page_size` max is 100 on `/products/mobile`.
  static const _mobilePageSize = 100;

  Future<List<ProductEntity>> _loadProducts({
    required String? categorie,
    required String? sousCategorie,
    required Map<String, int> subNameToId,
  }) async {
    try {
      final raw = <ProductEntity>[];
      var pageNum = 1;
      while (true) {
        final page = await _products.getMobileProducts(
          categorie: categorie,
          sousCategorie: sousCategorie,
          page: pageNum,
          pageSize: _mobilePageSize,
        );
        raw.addAll(page.items);
        if (!page.hasMore || page.items.isEmpty) break;
        pageNum++;
      }

      final items = raw.map((product) {
        final key = product.sousCategorie?.trim().toLowerCase();
        final subId = key == null || key.isEmpty ? null : subNameToId[key];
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
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint(
          '[catalog] products load failed categorie=$categorie '
          'sousCategorie=$sousCategorie: $e\n$st',
        );
      }
      rethrow;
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
