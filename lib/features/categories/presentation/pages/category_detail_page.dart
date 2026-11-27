import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/async_state_view.dart';
import 'package:my_madec/core/widgets/quick_filters_row.dart';
import 'package:my_madec/features/categories/domain/catalog_scope.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_state.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_filter_slider.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_products_grid.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_subcategory_tabs.dart';
import 'package:my_madec/features/categories/presentation/widgets/subcategory_products_section.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/shared/adapters/category_ui_adapter.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class CategoryDetailPage extends StatefulWidget {
  const CategoryDetailPage({super.key});

  @override
  State<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends State<CategoryDetailPage> {
  int? _loadedCategoryId;
  int? _selectedSubcategoryTabId;
  String? _expandedSectionName;
  String? _selectedTypeFilter;
  String? _selectedBrandFilter;
  bool _promotionsOnly = false;
  bool _newProductsOnly = false;

  void _resetFilters() {
    _selectedTypeFilter = null;
    _selectedBrandFilter = null;
    _expandedSectionName = null;
    _promotionsOnly = false;
    _newProductsOnly = false;
  }

  bool get _hasActiveFilter =>
      _selectedTypeFilter != null ||
      _selectedBrandFilter != null ||
      _promotionsOnly ||
      _newProductsOnly;

  int? _routeCategoryId(BuildContext context) =>
      int.tryParse(GoRouterState.of(context).pathParameters['id'] ?? '');

  void _syncRouteCategory(BuildContext context) {
    final id = _routeCategoryId(context);
    if (id == null || id == _loadedCategoryId) return;
    _loadedCategoryId = id;
    _selectedSubcategoryTabId = null;
    _resetFilters();
    // Grid / deep-link always open a ROOT category (IDs can collide with sous).
    context.read<CategoriesBloc>().add(
          CategoryDetailLoadRequested(id, scope: CatalogScope.root),
        );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncRouteCategory(context);
  }

  @override
  void didUpdateWidget(covariant CategoryDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRouteCategory(context);
  }

  Future<void> _loadCategory(int id) async {
    if (!mounted) return;
    setState(() {
      _loadedCategoryId = id;
      _selectedSubcategoryTabId = null;
      _resetFilters();
    });
    context.read<CategoriesBloc>().add(
          CategoryDetailLoadRequested(id, scope: CatalogScope.root),
        );
  }

  int _selectedRootId(CategoriesState state) {
    final pending = _loadedCategoryId ?? _routeCategoryId(context);
    if (pending != null) {
      for (final root in state.rootCategories) {
        if (root.id == pending) return pending;
      }
    }
    final category = state.selectedCategory;
    if (category == null) return 0;
    return category.parentId ?? category.id;
  }

  List<ProductEntity> _baseProducts(CategoriesState state, CategoryEntity category) {
    final all = state.categoryProducts;
    if (_selectedSubcategoryTabId != null) {
      return _productsForSubcategory(state, _selectedSubcategoryTabId!);
    }
    // Root view: keep API products as-is (already filtered by categorie).
    return all;
  }

  bool _productBelongsToSub(ProductEntity product, CategoryEntity sub) {
    if (product.subcategoryId != null && product.subcategoryId == sub.id) {
      return true;
    }
    final productSub = product.sousCategorie?.trim().toLowerCase();
    if (productSub == null || productSub.isEmpty) return false;
    return productSub == sub.name.trim().toLowerCase();
  }

  List<ProductEntity> _productsForSubcategory(
    CategoriesState state,
    int subcategoryId,
  ) {
    final sub =
        state.subcategories.where((s) => s.id == subcategoryId).firstOrNull;
    if (sub == null) return const [];
    return state.categoryProducts
        .where((p) => _productBelongsToSub(p, sub))
        .toList();
  }

  // Type = product.typeProduit only (client-facing classification, e.g.
  // "Flan", "Mayonnaise"). gamme/famille/sousFamille are ERP/sync fields —
  // back-office only, never read here for display or filtering.
  String? _productTypeLabel(ProductEntity product) {
    final type = product.typeProduit?.trim();
    return (type != null && type.isNotEmpty) ? type : null;
  }

  bool _productMatchesType(ProductEntity product, String type) {
    final value = product.typeProduit?.trim().toLowerCase();
    return value != null && value == type.trim().toLowerCase();
  }

  String? _matchingType(ProductEntity product, List<String> types) {
    for (final type in types) {
      if (_productMatchesType(product, type)) return type;
    }
    return null;
  }

  List<String> _deriveTypesFromProducts(List<ProductEntity> products) {
    final firstOrder = <String, int>{};
    for (final product in products) {
      final label = _productTypeLabel(product);
      if (label == null) continue;
      final current = firstOrder[label];
      if (current == null || product.sortOrder < current) {
        firstOrder[label] = product.sortOrder;
      }
    }
    final sorted = firstOrder.keys.toList()
      ..sort((a, b) {
        final byOrder = firstOrder[a]!.compareTo(firstOrder[b]!);
        if (byOrder != 0) return byOrder;
        return a.compareTo(b);
      });
    return sorted;
  }

  /// Keep catalog-tree type order; append any product-only types by sort_order.
  List<String> _mergeTypesPreservingOrder(
    List<String> treeTypes,
    List<ProductEntity> products,
  ) {
    final present = <String>{};
    for (final product in products) {
      final label = _productTypeLabel(product);
      if (label != null) present.add(label.toLowerCase());
    }
    if (present.isEmpty) return const [];

    final ordered = <String>[];
    final used = <String>{};
    for (final type in treeTypes) {
      final key = type.trim().toLowerCase();
      if (key.isEmpty || !present.contains(key) || used.contains(key)) continue;
      ordered.add(type);
      used.add(key);
    }

    for (final type in _deriveTypesFromProducts(products)) {
      final key = type.trim().toLowerCase();
      if (used.contains(key)) continue;
      ordered.add(type);
      used.add(key);
    }
    return ordered;
  }

  List<ProductEntity> _applyQuickFilters(List<ProductEntity> products) {
    var result = products;

    if (_selectedBrandFilter != null) {
      final brand = _selectedBrandFilter!.trim().toLowerCase();
      result = result.where((p) => p.brand.trim().toLowerCase() == brand).toList();
    }

    if (_selectedTypeFilter != null) {
      result = result
          .where((p) => _productMatchesType(p, _selectedTypeFilter!))
          .toList();
    }

    if (_promotionsOnly) {
      result = result.where((p) => p.discountRate > 0).toList();
    }

    if (_newProductsOnly) {
      result = result
          .where(
            (p) =>
                (p.description ?? '').toLowerCase().contains('nouveau') ||
                (p.name).toLowerCase().contains('nouveau'),
          )
          .toList();
    }

    return result;
  }

  Map<String, List<MockProduct>> _groupBySubcategories(
    CategoriesState state,
    List<ProductEntity> products,
  ) {
    if (state.subcategories.isEmpty) {
      return {
        context.s.get('common_products'): products.map(toMockProduct).toList(),
      };
    }

    final groups = <String, List<MockProduct>>{};
    for (final sub in state.subcategories) {
      final subProducts =
          products.where((p) => _productBelongsToSub(p, sub)).toList();
      if (subProducts.isNotEmpty) {
        groups[sub.name] = subProducts.map(toMockProduct).toList();
      }
    }

    // Never invent chunks across sous-categories — unmatched stay in one bucket.
    if (groups.isEmpty && products.isNotEmpty) {
      return {
        context.s.get('common_products'): products.map(toMockProduct).toList(),
      };
    }
    return groups;
  }

  Map<String, List<MockProduct>> _groupByTypes(
    List<ProductEntity> products,
    List<String> types,
  ) {
    if (types.isEmpty) {
      return {
        context.s.get('common_products'): products.map(toMockProduct).toList(),
      };
    }

    final groups = <String, List<MockProduct>>{
      for (final type in types) type: [],
    };
    final others = <MockProduct>[];

    for (final product in products) {
      final mock = toMockProduct(product);
      final match = _matchingType(product, types);
      if (match != null) {
        groups[match]!.add(mock);
      } else {
        final fallback = _productTypeLabel(product);
        if (fallback != null && groups.containsKey(fallback)) {
          groups[fallback]!.add(mock);
        } else {
          others.add(mock);
        }
      }
    }

    groups.removeWhere((_, value) => value.isEmpty);
    if (groups.isEmpty && others.isNotEmpty) {
      return {context.s.get('common_products'): others};
    }
    return groups;
  }

  Map<String, List<MockProduct>> _buildProductGroups(
    CategoriesState state,
    CategoryEntity category,
    List<ProductEntity> filteredProducts,
  ) {
    if (_expandedSectionName != null && !_hasActiveFilter) {
      final types = _typesForCategory(category, state);
      final groups = _selectedSubcategoryTabId != null
          ? _groupByTypes(filteredProducts, types)
          : _groupBySubcategories(state, filteredProducts);
      final sectionProducts = groups[_expandedSectionName] ?? [];
      return {_expandedSectionName!: sectionProducts};
    }

    if (_hasActiveFilter) {
      final title = _selectedTypeFilter ??
          _selectedSubcategoryName(state) ??
          category.name;
      return {
        title: filteredProducts.map(toMockProduct).toList(),
      };
    }

    if (_selectedSubcategoryTabId != null) {
      final types = _typesForCategory(category, state);
      return _groupByTypes(filteredProducts, types);
    }

    return _groupBySubcategories(state, filteredProducts);
  }

  // Type filter options follow admin sort_order from the catalog tree when
  // available; otherwise fall back to product sort_order (not A–Z).
  List<String> _typesForCategory(CategoryEntity category, CategoriesState state) {
    final products = _baseProducts(state, category);

    if (_selectedSubcategoryTabId != null) {
      final sub = state.subcategories
          .where((s) => s.id == _selectedSubcategoryTabId)
          .firstOrNull;
      if (sub != null && sub.types.isNotEmpty) {
        return _mergeTypesPreservingOrder(sub.types, products);
      }
    }

    if (category.parentId != null && category.types.isNotEmpty) {
      return _mergeTypesPreservingOrder(category.types, products);
    }

    return _deriveTypesFromProducts(products);
  }

  String? _selectedSubcategoryName(CategoriesState state) {
    if (_selectedSubcategoryTabId == null) return null;
    return state.subcategories
        .where((s) => s.id == _selectedSubcategoryTabId)
        .map((s) => s.name)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppHeader(
        showBackArrow: true,
        showNotifications: false,
        onBackPressed: context.canPop() ? () => context.pop() : () => context.go('/catalogue'),
        onSearchPressed: () => context.push('/search'),
      ),
      body: BlocBuilder<CategoriesBloc, CategoriesState>(
        builder: (context, state) {
          final category = state.selectedCategory;
          // Keep the top category filter visible while products reload.
          final blockingLoad = state.isLoading && category == null;
          return AsyncStateView(
            isLoading: blockingLoad,
            errorMessage: category == null ? state.errorMessage : null,
            isEmpty: category == null,
            onRetry: () {
              final id = _loadedCategoryId ?? _routeCategoryId(context);
              if (id != null) _loadCategory(id);
            },
            contentBuilder: (_) => _buildBody(context, state),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, CategoriesState state) {
    final category = state.selectedCategory!;
    final rootCategories = state.rootCategories.map(toMockCategory).toList();
    final selectedRootId = _selectedRootId(state);
    final baseProducts = _baseProducts(state, category);
    final filteredProducts = _applyQuickFilters(baseProducts);
    final types = _typesForCategory(category, state);
    final productGroups = _buildProductGroups(state, category, filteredProducts);
    final showSectionPreviews = !_hasActiveFilter && _expandedSectionName == null;
    final productsLoading = state.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CategoryFilterSlider(
          categories: rootCategories,
          selectedCategoryId: selectedRootId,
          onCategorySelected: (cat) {
            if (cat.id == selectedRootId) return;
            _loadCategory(cat.id);
            context.go('/catalogue/categories/${cat.id}');
          },
        ),
        if (state.errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              state.errorMessage!,
              style: const TextStyle(color: Color(0xFFEB001B), fontSize: 13),
            ),
          ),
        if (state.subcategories.isNotEmpty)
          CategorySubcategoryTabs(
            subcategories: state.subcategories,
            selectedSubcategoryId: _selectedSubcategoryTabId,
            onSelected: (id) => setState(() {
              _selectedSubcategoryTabId = id;
              _resetFilters();
            }),
          ),
        QuickFiltersRow(
          brands: category.brands,
          types: types,
          selectedType: _selectedTypeFilter,
          selectedBrand: _selectedBrandFilter,
          promotionsOnly: _promotionsOnly,
          newProductsOnly: _newProductsOnly,
          onTypeChanged: (value) => setState(() {
            _selectedTypeFilter = value;
            _expandedSectionName = null;
          }),
          onBrandChanged: (value) => setState(() {
            _selectedBrandFilter = value;
            _expandedSectionName = null;
          }),
          onPromotionsChanged: (value) => setState(() {
            _promotionsOnly = value;
            _expandedSectionName = null;
          }),
          onNewProductsChanged: (value) => setState(() {
            _newProductsOnly = value;
            _expandedSectionName = null;
          }),
        ),
        Expanded(
          child: productsLoading
              ? const Center(child: CircularProgressIndicator())
              : showSectionPreviews
                  ? _buildSectionPreviews(productGroups)
                  : _buildFlatProductView(productGroups),
        ),
      ],
    );
  }

  Widget _buildSectionPreviews(Map<String, List<MockProduct>> groups) {
    if (groups.isEmpty) {
      return Center(
        child: Text(
          context.s.get('category_no_products'),
          style: const TextStyle(color: Color(0xFFADBCC3)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: groups.entries.map((entry) {
        return SubcategoryProductsSection(
          subcategory: MockCategory(
            id: 0,
            name: entry.key,
            image: '',
          ),
          products: entry.value,
          onViewMore: () => setState(() => _expandedSectionName = entry.key),
        );
      }).toList(),
    );
  }

  Widget _buildFlatProductView(Map<String, List<MockProduct>> groups) {
    if (groups.isEmpty) {
      return Center(
        child: Text(
          context.s.get('category_no_products_filter'),
          style: const TextStyle(color: Color(0xFFADBCC3)),
        ),
      );
    }

    final entry = groups.entries.first;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Text(
            entry.key,
            style: const TextStyle(
              color: Color(0xFF1E1E1E),
              fontSize: 20,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        CategoryProductsGrid(products: entry.value),
      ],
    );
  }
}
