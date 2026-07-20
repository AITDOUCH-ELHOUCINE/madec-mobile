import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/friendly_error_view.dart';
import 'package:my_madec/features/brands/presentation/widgets/brand_grid_tile.dart';

class BrandsPage extends StatefulWidget {
  const BrandsPage({super.key});

  @override
  State<BrandsPage> createState() => _BrandsPageState();
}

class _BrandsPageState extends State<BrandsPage> {
  bool _loading = true;
  String? _error;
  List<({int id, String code, String label})> _brands = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final brands = await ServiceLocator.brandsRepository.getBrands();
      if (!mounted) return;
      setState(() {
        _brands = brands;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = ApiErrorMapper.fromException(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppHeader(
        onBackPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/catalogue');
          }
        },
        onSearchPressed: () => context.push('/search'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? FriendlyErrorView(message: _error!, onRetry: _load)
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Text(
                          context.s.get('common_brands'),
                          style: const TextStyle(
                            color: Color(0xFF181725),
                            fontSize: 24,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (_brands.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            context.s.get('search_no_results'),
                            style: TextStyle(
                              color: colors.textMuted,
                              fontSize: 14,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 83,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final brand = _brands[index];
                              return BrandGridTile(
                                label: brand.label,
                                onTap: () => context.push(
                                  '/catalogue/brands/${brand.id}',
                                  extra: brand,
                                ),
                              );
                            },
                            childCount: _brands.length,
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
