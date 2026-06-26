import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/friendly_error_view.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_image.dart';
import 'package:my_madec/shared/adapters/category_ui_adapter.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';
import '../../../promotions/presentation/widgets/promo_card_item.dart';

class LiquidationsPage extends StatefulWidget {
  const LiquidationsPage({super.key});

  @override
  State<LiquidationsPage> createState() => _LiquidationsPageState();
}

class _LiquidationsPageState extends State<LiquidationsPage> {
  List<MockCategory> categories = [];
  List<CategoryEntity> _allCategories = [];
  List<MockProduct> allProducts = [];
  int selectedCategoryIndex = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final cats = await ServiceLocator.categoriesRepository.getCategories();
      final prods = await ServiceLocator.productsRepository.getMobileProducts(
        pageSize: 100,
        isLiquidation: true,
      );

      const toutCategory = MockCategory(
        id: 0,
        name: 'liquidations',
        image: 'liquidations.png',
      );

      if (!mounted) return;
      setState(() {
        _allCategories = cats;
        final topLevel = cats.where((c) => c.isRoot).map(toMockCategory).toList();
        categories = [toutCategory, ...topLevel];
        allProducts = prods.items.map(toMockProduct).toList();
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = ApiErrorMapper.fromException(e);
      });
    }
  }

  List<MockProduct> get displayedProducts {
    if (selectedCategoryIndex == 0 || categories.isEmpty) {
      return allProducts;
    }
    final selectedCatId = categories[selectedCategoryIndex].id;
    final subIds = _allCategories
        .where((c) => c.parentId == selectedCatId)
        .map((c) => c.id)
        .toSet();
    final filtered =
        allProducts.where((p) => subIds.contains(p.subcategoryId)).toList();
    return filtered.isEmpty ? allProducts.take(4).toList() : filtered;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.iconButtonBackground,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back,
              color: Color(0xFF00578F),
              size: 20,
            ),
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(
          context.s.get('liquidations_title'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF00578F),
            fontSize: 20,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: FriendlyErrorView(
                    message: _error!,
                    onRetry: _loadData,
                  ),
                )
              : categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Horizontal Categories Filter
                Container(
                  color: const Color(0xFFF7F7F9),
                  height: 110,
                  width: double.infinity,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 4),
                    itemBuilder: (context, index) {
                      final isSelected = index == selectedCategoryIndex;
                      final cat = categories[index];
                      return GestureDetector(
                        onTap: () =>
                            setState(() => selectedCategoryIndex = index),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 87,
                            padding:
                                const EdgeInsets.only(top: 8, bottom: 2),
                            decoration: isSelected
                                ? const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                          width: 2,
                                          color: Color(0xFF00578F)),
                                    ),
                                  )
                                : null,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0x5100578F)
                                        : colors.surface,
                                    borderRadius: BorderRadius.circular(6),
                                    image: cat.image.isNotEmpty
                                        ? DecorationImage(
                                            image: CategoryGridImage.resolve(
                                              cat.image,
                                            ),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: cat.image.isEmpty
                                      ? Icon(
                                          Icons.grid_view_rounded,
                                          color: isSelected
                                              ? const Color(0xFF00578F)
                                              : const Color(0xFFAEBCC4),
                                          size: 28,
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: 28,
                                  child: Text(
                                    cat.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF00578F),
                                      fontSize: 10,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w600,
                                      height: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Products Grid
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16.0),
                    child: displayedProducts.isEmpty
                        ? Center(
                            child: Text(
                              context.s.get('liquidations_empty_category'),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: displayedProducts.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16.0,
                              mainAxisSpacing: 16.0,
                              mainAxisExtent: 310.0,
                            ),
                            itemBuilder: (context, index) {
                              return PromoCardItem(
                                  product: displayedProducts[index]);
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
