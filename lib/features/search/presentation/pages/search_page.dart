import 'package:my_madec/core/constants/storage_keys.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/widgets/friendly_error_view.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_products_grid.dart';
import 'package:my_madec/shared/adapters/category_ui_adapter.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _recentSearchesKey = StorageKeys.recentSearches;
const _recentSearchesMax = 8;

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  List<MockProduct> _allProducts = [];
  bool _loading = false;
  String? _error;
  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onQueryChanged);
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recentSearchesKey);
    if (raw == null || !mounted) return;
    try {
      final list = (jsonDecode(raw) as List).cast<String>();
      setState(() => _recentSearches = list);
    } catch (_) {
      // Corrupt/legacy value — ignore.
    }
  }

  Future<void> _saveRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recentSearchesKey, jsonEncode(_recentSearches));
  }

  void _commitRecentSearch(String term) {
    final trimmed = term.trim();
    if (trimmed.length < 2) return;
    setState(() {
      _recentSearches.removeWhere((t) => t.toLowerCase() == trimmed.toLowerCase());
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > _recentSearchesMax) {
        _recentSearches = _recentSearches.sublist(0, _recentSearchesMax);
      }
    });
    _saveRecentSearches();
  }

  void _removeRecentSearch(String term) {
    setState(() => _recentSearches.remove(term));
    _saveRecentSearches();
  }

  void _applyRecentSearch(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
  }

  @override
  void dispose() {
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Incremented per request so a slow, older response can't overwrite a newer one.
  int _searchSeq = 0;

  Future<void> _loadProducts() async {
    final seq = ++_searchSeq;
    final q = _controller.text.trim();
    if (q.length < 2) {
      setState(() {
        _allProducts = [];
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ServiceLocator.productsRepository.searchProducts(
        query: q,
        pageSize: 50,
      );
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _allProducts = page.items.map(toMockProduct).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _error = ApiErrorMapper.fromException(e);
        _loading = false;
      });
    }
  }

  void _onQueryChanged() {
    _loadProducts();
  }

  List<MockProduct> get _displayedProducts => _allProducts;

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _controller.text.trim().isNotEmpty;
    final products = _displayedProducts;

    return Scaffold(
      // Figma: white on "recent searches" (empty query), light grey on results.
      backgroundColor: _controller.text.trim().isEmpty
          ? Colors.white
          : const Color(0xFFF8F8F8),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: SafeArea(
          bottom: false,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 36,
              height: 36,
              child: Material(
                color: AppColors.secondary,
                shape: const StadiumBorder(),
                child: InkWell(
                  onTap: _goBack,
                  customBorder: const StadiumBorder(),
                  child: const Icon(
                    Icons.chevron_left,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFEFF1F5)),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onSubmitted: _commitRecentSearch,
                style: const TextStyle(
                  color: Color(0xFF1E1E1E),
                  fontSize: 14,
                  fontFamily: 'Inter',
                ),
                decoration: InputDecoration(
                  hintText: context.s.get('search_hint'),
                  hintStyle: const TextStyle(
                    color: Color(0xFFADBCC3),
                    fontSize: 14,
                    fontFamily: 'Inter',
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF00578F),
                    size: 22,
                  ),
                  suffixIcon: hasQuery
                      ? IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Color(0xFFADBCC3),
                            size: 20,
                          ),
                          onPressed: () {
                            _controller.clear();
                            _focusNode.requestFocus();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          if (hasQuery && products.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                '${products.length} résultat${products.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  color: Color(0xFF979797),
                  fontSize: 13,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          Expanded(child: _buildBody(hasQuery, products)),
        ],
      ),
    );
  }

  Widget _buildBody(bool hasQuery, List<MockProduct> products) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: FriendlyErrorView(
          message: _error!,
          onRetry: _loadProducts,
        ),
      );
    }

    if (!hasQuery && _recentSearches.isNotEmpty) {
      return _buildRecentSearches();
    }

    if (products.isEmpty) {
      return Center(
        child: Text(
          hasQuery
              ? (hasQuery && _controller.text.trim().length < 2
                  ? context.s.get('search_min_chars')
                  : context.s.get('search_no_results'))
              : context.s.get('search_prompt'),
          style: const TextStyle(
            color: Color(0xFFADBCC3),
            fontSize: 14,
            fontFamily: 'Inter',
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        CategoryProductsGrid(products: products),
      ],
    );
  }

  Widget _buildRecentSearches() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            context.s.get('search_recent'),
            style: const TextStyle(
              color: Color(0xFF1E1E1E),
              fontSize: 14,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        for (final term in _recentSearches)
          InkWell(
            onTap: () => _applyRecentSearch(term),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.history, size: 18, color: Color(0xFFADBCC3)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      term,
                      style: const TextStyle(
                        color: Color(0xFF1E1E1E),
                        fontSize: 14,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => _removeRecentSearch(term),
                    borderRadius: BorderRadius.circular(16),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 16, color: Color(0xFFADBCC3)),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
