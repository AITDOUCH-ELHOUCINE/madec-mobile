import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/friendly_error_view.dart';
import 'package:my_madec/core/widgets/product_detail_content.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/shared/adapters/category_ui_adapter.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool _loading = true;
  String? _error;
  MockProduct? _product;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final id = int.tryParse(
      GoRouterState.of(context).pathParameters['id'] ?? '',
    );
    if (id == null) {
      setState(() {
        _loading = false;
        _error = 'Produit introuvable';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final entity = await ServiceLocator.productsRepository.getProductById(id);
      if (!mounted) return;
      setState(() {
        _product = toMockProduct(entity);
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

  void _addToCart(int quantity) {
    final product = _product;
    if (product == null) return;

    context.read<CartBloc>().add(
          CartProductAdded(
            ProductEntity(
              id: product.id,
              productCode: product.productCode,
              name: product.title,
              gamme: product.brand,
              unit: product.contenance,
              finalPrice: product.price,
              imagePath: product.image,
            ),
            quantity: quantity,
          ),
        );
    context.push('/cart');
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
            context.go('/home');
          }
        },
        onSearchPressed: () => context.push('/search'),
        showNotifications: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? FriendlyErrorView(message: _error!, onRetry: _load)
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: ProductDetailContent(
                    product: _product!,
                    onAddToCart: _addToCart,
                  ),
                ),
    );
  }
}
