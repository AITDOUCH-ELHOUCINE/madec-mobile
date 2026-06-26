import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/friendly_error_view.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_products_grid.dart';
import 'package:my_madec/shared/adapters/category_ui_adapter.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class BrandDetailPage extends StatefulWidget {
  const BrandDetailPage({
    required this.brandId,
    this.brandCode,
    this.brandLabel,
    super.key,
  });

  final int brandId;
  final String? brandCode;
  final String? brandLabel;

  @override
  State<BrandDetailPage> createState() => _BrandDetailPageState();
}

class _BrandDetailPageState extends State<BrandDetailPage> {
  bool _loading = true;
  String? _error;
  String _title = '';
  List<MockProduct> _products = [];

  @override
  void initState() {
    super.initState();
    _title = widget.brandLabel ?? '';
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      var code = widget.brandCode;
      var label = _title;

      if (code == null || code.isEmpty || label.isEmpty) {
        final brands = await ServiceLocator.brandsRepository.getBrands();
        for (final brand in brands) {
          if (brand.id == widget.brandId) {
            code = brand.code;
            label = brand.label;
            break;
          }
        }
      }

      if (code == null || code.isEmpty) {
        throw Exception('Marque introuvable');
      }

      final response = await ServiceLocator.productsRepository.getMobileProducts(
        societyCode: code,
        pageSize: 100,
      );

      if (!mounted) return;
      setState(() {
        _title = label.isNotEmpty ? label : code!;
        _products = response.items.map(toMockProduct).toList();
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
            context.go('/catalogue/brands');
          }
        },
        onSearchPressed: () => context.push('/search'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? FriendlyErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Text(
                          _title,
                          style: const TextStyle(
                            color: Color(0xFF181725),
                            fontSize: 22,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      CategoryProductsGrid(products: _products),
                    ],
                  ),
                ),
    );
  }
}
