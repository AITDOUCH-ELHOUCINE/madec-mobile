import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class HomeData {
  const HomeData({
    required this.promotions,
    required this.liquidations,
    required this.newArrivals,
    required this.frequentPurchases,
    required this.categories,
    required this.recentOrders,
    this.banners = const [],
    this.plafondRemaining,
    this.plafondMensuel,
    this.plafondSpent = 0,
    this.unreadNotifications = 0,
  });

  final List<ProductEntity> promotions;
  final List<ProductEntity> liquidations;
  final List<ProductEntity> newArrivals;
  final List<ProductEntity> frequentPurchases;
  final List<CategoryEntity> categories;
  final List<OrderEntity> recentOrders;
  final List<BannerEntity> banners;
  final double? plafondRemaining;
  final double? plafondMensuel;
  final double plafondSpent;
  final int unreadNotifications;

  HomeData copyWith({
    List<ProductEntity>? promotions,
    List<ProductEntity>? liquidations,
    List<ProductEntity>? newArrivals,
    List<ProductEntity>? frequentPurchases,
    List<CategoryEntity>? categories,
    List<OrderEntity>? recentOrders,
    List<BannerEntity>? banners,
    double? plafondRemaining,
    double? plafondMensuel,
    double? plafondSpent,
    int? unreadNotifications,
  }) {
    return HomeData(
      promotions: promotions ?? this.promotions,
      liquidations: liquidations ?? this.liquidations,
      newArrivals: newArrivals ?? this.newArrivals,
      frequentPurchases: frequentPurchases ?? this.frequentPurchases,
      categories: categories ?? this.categories,
      recentOrders: recentOrders ?? this.recentOrders,
      banners: banners ?? this.banners,
      plafondRemaining: plafondRemaining ?? this.plafondRemaining,
      plafondMensuel: plafondMensuel ?? this.plafondMensuel,
      plafondSpent: plafondSpent ?? this.plafondSpent,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    );
  }
}

abstract class HomeRepository {
  Future<HomeData> loadHome();
}
