import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/async_state_view.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_state.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_tile.dart';

class _CatalogueGridItem {
  const _CatalogueGridItem.category(this.category)
      : title = null,
        image = null,
        route = null;

  const _CatalogueGridItem.extra({
    required this.title,
    required this.image,
    required this.route,
  }) : category = null;

  final CategoryEntity? category;
  final String? title;
  final String? image;
  final String? route;
}

List<_CatalogueGridItem> _buildCatalogueGridItems({
  required List<CategoryEntity> categories,
  required String liquidationsTitle,
  required String promotionsTitle,
}) {
  return [
    ...categories.map(_CatalogueGridItem.category),
    _CatalogueGridItem.extra(
      title: liquidationsTitle,
      image: 'assets/images/liquidations.png',
      route: '/liquidations',
    ),
    _CatalogueGridItem.extra(
      title: promotionsTitle,
      image: 'assets/images/promotions.png',
      route: '/promotions',
    ),
  ];
}

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<CategoriesBloc>();
      if (bloc.state.categories.isEmpty && !bloc.state.isLoading) {
        bloc.add(const CategoriesLoadRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        showBackArrow: false,
        showNotifications: false,
        onSearchPressed: () => context.push('/search'),
      ),
      body: BlocBuilder<CategoriesBloc, CategoriesState>(
        builder: (context, state) {
          final categories = state.rootCategories;

          return AsyncStateView(
            isLoading: state.isLoading,
            errorMessage: state.errorMessage,
            isEmpty: categories.isEmpty,
            onRetry: () =>
                context.read<CategoriesBloc>().add(CategoriesLoadRequested()),
            contentBuilder: (_) {
              final gridItems = _buildCatalogueGridItems(
                categories: categories,
                liquidationsTitle: context.s.get('liquidations_title'),
                promotionsTitle: context.s.get('home_promotions'),
              );

              final screenWidth = MediaQuery.sizeOf(context).width;
              const horizontalPadding = 32.0;
              const crossAxisSpacing = 12.0;
              const crossAxisCount = 3;
              final cellWidth =
                  (screenWidth - horizontalPadding - crossAxisSpacing) /
                      crossAxisCount;
              final imageSide = math.min(
                CategoryGridTile.imageSizeDefault,
                cellWidth,
              );
              const imageTextGap = 8.0;
              const textBlockHeight = 40.0;
              final tileHeight = imageSide + imageTextGap + textBlockHeight;

              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    sliver: SliverGrid(
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: crossAxisSpacing,
                        mainAxisSpacing: 16,
                        childAspectRatio: cellWidth / tileHeight,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = gridItems[index];

                          if (item.category != null) {
                            final cat = item.category!;
                            return CategoryGridTile(
                              name: cat.name,
                              image: cat.image,
                              imageSize: imageSide,
                              onTap: () => context.push(
                                '/catalogue/categories/${cat.id}',
                              ),
                            );
                          }

                          return CategoryGridTile(
                            name: item.title!,
                            image: item.image,
                            imageSize: imageSide,
                            onTap: () => context.push(item.route!),
                          );
                        },
                        childCount: gridItems.length,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
