import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/async_state_view.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_state.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_tile.dart';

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
            contentBuilder: (_) => CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 183 / 203.2,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final cat = categories[index];

                        return CategoryGridTile(
                          name: cat.name,
                          image: cat.image,
                          onTap: () =>
                              context.push('/catalogue/categories/${cat.id}'),
                        );
                      },
                      childCount: categories.length,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverToBoxAdapter(
                    child: SizedBox(
                      height: 203.2,
                      child: Row(
                        children: [
                          Expanded(
                            child: _PromoLiquidationCard(
                              title: context.s.get('liquidations_title'),
                              imagePath: 'assets/images/liquidations.png',
                              onTap: () => context.push('/liquidations'),
                            ),
                          ),
                          const SizedBox(width: 21),
                          Expanded(
                            child: _PromoLiquidationCard(
                              title: context.s.get('home_promotions'),
                              imagePath: 'assets/images/promotions.png',
                              onTap: () => context.push('/promotions'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Figma Group427319062 — carte 183×203, titre blanc sur l'image.
class _PromoLiquidationCard extends StatelessWidget {
  const _PromoLiquidationCard({
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  final String title;
  final String imagePath;
  final VoidCallback onTap;

  static const _titleStyle = TextStyle(
    color: Colors.white,
    fontSize: 18,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: -0.40,
  );

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          height: 203.2,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: _titleStyle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
