import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/async_state_view.dart';
import 'package:my_madec/core/widgets/quick_filters_row.dart';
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
  String? _expandedTypeName;
  String? _selectedTypeFilter;
  String? _selectedBrandFilter;

  void _resetFilters() {
    _selectedTypeFilter = null;
    _selectedBrandFilter = null;
    _expandedTypeName = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = int.tryParse(GoRouterState.of(context).pathParameters['id'] ?? '');
    if (id != null && id != _loadedCategoryId) {
      _loadedCategoryId = id;
      _selectedSubcategoryTabId = null;
      _resetFilters();
      _loadCategory(id);
    }
  }

  Future<void> _loadCategory(int id) async {
    if (mounted) {
      context.read<CategoriesBloc>().add(CategoryDetailLoadRequested(id));
    }
  }

  List<ProductEntity> _baseProducts(CategoriesState state, CategoryEntity category) {
    final all = state.categoryProducts;
    if (_selectedSubcategoryTabId != null) {
      return _productsForSubcategoryEntity(state, _selectedSubcategoryTabId!);
    }

    if (state.subcategories.isNotEmpty) {
      final merged = <ProductEntity>[];
      for (final sub in state.subcategories) {
        merged.addAll(_productsForSubcategoryEntity(state, sub.id));
      }
      return merged.isEmpty ? all : merged;
    }

    final byCategory =
        all.where((p) => p.subcategoryId == category.id).toList();
    return byCategory.isEmpty ? all : byCategory;
  }

  List<ProductEntity> _productsForSubcategoryEntity(
    CategoriesState state,
    int subcategoryId,
  ) {
    final all = state.categoryProducts;
    if (all.isEmpty) return const [];

    final filtered = all.where((p) => p.subcategoryId == subcategoryId).toList();
    if (filtered.isNotEmpty) return filtered;

    final subs = state.subcategories;
    if (subs.isEmpty) return all;

    final idx = subs.indexWhere((s) => s.id == subcategoryId);
    if (idx < 0) return all.take(4).toList();

    final chunk = (all.length / subs.length).ceil().clamp(1, all.length);
    final start = (idx * chunk).clamp(0, all.length);
    return all.skip(start).take(chunk).toList();
  }

  bool _productMatchesType(ProductEntity product, String type) {
    final normalized = type.trim().toLowerCase();
    final candidates = [
      product.sousCategorie,
      product.sousFamille,
      product.famille,
    ];
    return candidates.any(
      (value) => value != null && value.trim().toLowerCase() == normalized,
    );
  }

  String? _matchingType(ProductEntity product, List<String> types) {
    for (final type in types) {
      if (_productMatchesType(product, type)) return type;
    }
    return null;
  }

  List<ProductEntity> _applyQuickFilters(List<ProductEntity> products) {
    var result = products;

    if (_selectedBrandFilter != null) {
      final brand = _selectedBrandFilter!.trim().toLowerCase();
      result = result
          .where(
            (p) => (p.societyCode ?? p.gamme ?? '').trim().toLowerCase() == brand,
          )
          .toList();
    }

    if (_selectedTypeFilter != null) {
      result = result
          .where((p) => _productMatchesType(p, _selectedTypeFilter!))
          .toList();
    }

    return result;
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
        others.add(mock);
      }
    }

    groups.removeWhere((_, value) => value.isEmpty);
    if (groups.isEmpty && others.isNotEmpty) {
      return {context.s.get('common_products'): others};
    }
    return groups;
  }

  List<String> _typesForCategory(CategoryEntity category, CategoriesState state) {
    if (_selectedSubcategoryTabId != null) {
      final sub = state.subcategories
          .where((s) => s.id == _selectedSubcategoryTabId)
          .firstOrNull;
      if (sub != null && sub.types.isNotEmpty) return sub.types;
    }
    if (category.types.isNotEmpty) return category.types;
    return state.subcategories.map((s) => s.name).where((n) => n.isNotEmpty).toList();
  }

  int _selectedRootId(CategoriesState state) {
    final category = state.selectedCategory;
    if (category == null) return 0;
    return category.parentId ?? category.id;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppHeader(
        showBackArrow: true,
        onBackPressed: context.canPop() ? () => context.pop() : () => context.go('/catalogue'),
        onSearchPressed: () => context.push('/search'),
      ),
      body: BlocBuilder<CategoriesBloc, CategoriesState>(
        builder: (context, state) {
          final category = state.selectedCategory;
          return AsyncStateView(
            isLoading: state.isLoading,
            errorMessage: state.errorMessage,
            isEmpty: category == null,
            onRetry: () {
              final id = _loadedCategoryId;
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
    final typeGroups = _groupByTypes(filteredProducts, types);
    final activeTypeView = _selectedTypeFilter ?? _expandedTypeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CategoryFilterSlider(
          categories: rootCategories,
          selectedCategoryId: selectedRootId,
          onCategorySelected: (cat) {
            if (cat.id == selectedRootId) return;
            context.go('/catalogue/categories/${cat.id}');
          },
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
          onTypeChanged: (value) => setState(() {
            _selectedTypeFilter = value;
            _expandedTypeName = value;
          }),
          onBrandChanged: (value) => setState(() {
            _selectedBrandFilter = value;
            _expandedTypeName = null;
          }),
        ),
        Expanded(
          child: activeTypeView != null
              ? _buildExpandedTypeView(
                  category,
                  typeGroups[activeTypeView] ??
                      filteredProducts.map(toMockProduct).toList(),
                  activeTypeView,
                )
              : _buildTypeSections(typeGroups),
        ),
      ],
    );
  }

  Widget _buildExpandedTypeView(
    CategoryEntity category,
    List<MockProduct> products,
    String typeName,
  ) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: TextButton.icon(
            onPressed: () => setState(() {
              if (_selectedTypeFilter != null) {
                _selectedTypeFilter = null;
              }
              _expandedTypeName = null;
            }),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF00578F), size: 18),
            label: Text(
              category.name,
              style: const TextStyle(
                color: Color(0xFF00578F),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Text(
            typeName,
            style: const TextStyle(
              color: Color(0xFF00578F),
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (products.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                context.s.get('category_no_products_filter'),
                style: TextStyle(color: Color(0xFFADBCC3)),
              ),
            ),
          )
        else
          CategoryProductsGrid(products: products),
      ],
    );
  }

  Widget _buildTypeSections(Map<String, List<MockProduct>> typeGroups) {
    if (typeGroups.isEmpty) {
      return Center(
        child: Text(
          context.s.get('category_no_products'),
          style: TextStyle(color: Color(0xFFADBCC3)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: typeGroups.entries.map((entry) {
        return SubcategoryProductsSection(
          subcategory: MockCategory(
            id: 0,
            name: entry.key,
            image: '',
          ),
          products: entry.value,
          onViewMore: () => setState(() => _expandedTypeName = entry.key),
        );
      }).toList(),
    );
  }
}
