import 'dart:async';

import 'package:my_madec/features/categories/domain/category_display_order.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/categories/domain/repositories/categories_repository.dart';
import 'package:my_madec/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:my_madec/features/home/domain/repositories/home_repository.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/orders/domain/repositories/orders_repository.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/features/products/domain/repositories/products_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({
    required DashboardRepository dashboardRepository,
    required CategoriesRepository categoriesRepository,
    required ProductsRepository productsRepository,
    required OrdersRepository ordersRepository,
  })  : _dashboardRepository = dashboardRepository,
        _categoriesRepository = categoriesRepository,
        _productsRepository = productsRepository,
        _ordersRepository = ordersRepository;

  final DashboardRepository _dashboardRepository;
  final CategoriesRepository _categoriesRepository;
  final ProductsRepository _productsRepository;
  final OrdersRepository _ordersRepository;

  @override
  Future<HomeData> loadHome() async {
    // Dashboard is required — without it the home screen has no core content.
    final dashboard = await _dashboardRepository.getDashboard();
    _categoriesRepository.seedTreeCache(dashboard.mobileCatalog);

    final categoriesFuture = _safeCategories();
    final promotionsFuture = _safePromotions();
    final liquidationsFuture = _loadLiquidations();

    final categories = await categoriesFuture;
    final promotions = await promotionsFuture;
    final liquidationItems = await liquidationsFuture;
    final recentOrders = await _enrichRecentOrders(dashboard.recentOrders);

    // Nouveautés + achats fréquents: admin dashboard only (no catalog filler).
    final newArrivals = dashboard.newArrivals;
    var frequentPurchases = dashboard.frequentProducts;
    if (frequentPurchases.isEmpty) {
      frequentPurchases =
          await _withCatalogPrices(_frequentFromOrders(recentOrders));
    }

    return HomeData(
      promotions: promotions,
      liquidations: liquidationItems,
      newArrivals: newArrivals,
      frequentPurchases: frequentPurchases,
      categories: CategoryDisplayOrder.sortRoots(categories),
      recentOrders: recentOrders,
      banners: dashboard.banners,
      plafondRemaining: dashboard.plafond.remaining,
      plafondMensuel: dashboard.plafond.plafondMensuel,
      plafondSpent: dashboard.plafond.spentThisMonth,
      unreadNotifications: dashboard.unreadNotifications,
    );
  }

  Future<List<CategoryEntity>> _safeCategories() async {
    try {
      return await _categoriesRepository.getCategories();
    } catch (_) {
      return const [];
    }
  }

  Future<List<ProductEntity>> _safePromotions() async {
    try {
      final page = await _productsRepository.getMobileProducts(
        pageSize: 8,
        hasDiscount: true,
      );
      return page.items;
    } catch (_) {
      return const [];
    }
  }

  /// Les lignes de commande d'aperçu n'ont pas de prix: on le récupère depuis
  /// le catalogue (par code produit). En cas d'échec, on garde l'entrée telle quelle.
  Future<List<ProductEntity>> _withCatalogPrices(
    List<ProductEntity> products,
  ) {
    return Future.wait(products.map((product) async {
      final price = product.finalPrice ?? product.basePrice;
      if (price != null && price > 0) return product;
      try {
        final full = await _productsRepository
            .getProductByCode(product.productCode)
            .timeout(const Duration(seconds: 4));
        return full;
      } catch (_) {
        return product;
      }
    }));
  }

  List<ProductEntity> _frequentFromOrders(List<OrderEntity> orders) {
    final seen = <String>{};
    final products = <ProductEntity>[];

    for (final order in orders) {
      for (final line in order.lines) {
        final code = line.productCode.trim();
        if (code.isEmpty || seen.contains(code)) continue;
        seen.add(code);

        products.add(
          ProductEntity(
            id: line.id,
            productCode: code,
            name: line.productName,
            finalPrice: line.unitPrice,
            imagePath: line.imagePath,
            unit: line.blQuantity != null ? '${line.blQuantity}' : null,
          ),
        );

        if (products.length >= 8) return products;
      }
    }

    return products;
  }

  Future<List<ProductEntity>> _loadLiquidations() async {
    try {
      final page = await _productsRepository.getMobileProducts(
        pageSize: 8,
        isLiquidation: true,
      );
      return page.items;
    } catch (_) {
      return const [];
    }
  }

  Future<List<OrderEntity>> _enrichRecentOrders(List<OrderEntity> orders) async {
    if (orders.isEmpty) return orders;

    final missingPreviews = orders.any(
      (order) =>
          order.lines.isEmpty ||
          order.lines.every(
            (line) => line.imagePath == null || line.imagePath!.trim().isEmpty,
          ),
    );
    if (!missingPreviews) return orders;

    try {
      final page = await _ordersRepository
          .getMyOrders()
          .timeout(const Duration(seconds: 4));
      final byId = {for (final order in page.items) order.id: order};
      return orders.map((order) {
        final enriched = byId[order.id];
        if (enriched == null || enriched.lines.isEmpty) return order;
        return OrderEntity(
          id: order.id,
          sorderCode: order.sorderCode,
          status: order.status,
          amount: order.amount,
          dueamount: order.dueamount,
          blAmount: order.blAmount ?? enriched.blAmount,
          fixedtax: order.fixedtax,
          paymentMode: order.paymentMode,
          notes: order.notes,
          createdAt: order.createdAt,
          updatedAt: order.updatedAt,
          lines: enriched.lines,
          lineCount: enriched.lineCount ?? enriched.lines.length,
          statusHistory: order.statusHistory,
        );
      }).toList();
    } on TimeoutException {
      return orders;
    } catch (_) {
      return orders;
    }
  }
}
