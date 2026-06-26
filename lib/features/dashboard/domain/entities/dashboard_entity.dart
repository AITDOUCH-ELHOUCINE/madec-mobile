import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class PlafondEntity {
  const PlafondEntity({
    this.plafondMensuel,
    required this.spentThisMonth,
    this.remaining,
  });

  final double? plafondMensuel;
  final double spentThisMonth;
  final double? remaining;
}

class BannerEntity {
  const BannerEntity({
    required this.id,
    this.title,
    this.subtitle,
    this.imagePath,
    this.linkUrl,
    this.position = 0,
  });

  final int id;
  final String? title;
  final String? subtitle;
  final String? imagePath;
  final String? linkUrl;
  final int position;

  String? get imageUrl {
    final resolved = AppConfig.resolveMediaUrl(imagePath);
    return resolved.isEmpty ? null : resolved;
  }
}

class DashboardEntity {
  const DashboardEntity({
    required this.user,
    required this.plafond,
    required this.recentOrders,
    required this.banners,
    this.newArrivals = const [],
    this.frequentProducts = const [],
    this.unreadNotifications = 0,
    this.mobileCatalog = const [],
  });

  final AuthUserEntity user;
  final PlafondEntity plafond;
  final List<OrderEntity> recentOrders;
  final List<BannerEntity> banners;
  final List<ProductEntity> newArrivals;
  final List<ProductEntity> frequentProducts;
  final int unreadNotifications;
  final List<Map<String, dynamic>> mobileCatalog;
}
