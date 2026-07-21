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

  /// Monthly credit ceiling set in back-office (`PATCH /users/{id}/plafond`).
  /// `null` = unlimited (no plafond enforcement).
  final double? plafondMensuel;

  /// Σ dueamount of non-cancelled orders in the current calendar month.
  final double spentThisMonth;

  /// Solde = max(0, plafond_mensuel − spent). `null` when unlimited.
  final double? remaining;

  /// Parses `GET /users/me/plafond` (and dashboard `plafond` block).
  ///
  /// ```json
  /// {
  ///   "plafond_mensuel": 5000.0,
  ///   "spent_this_month": 1200.5,
  ///   "remaining": 3799.5
  /// }
  /// ```
  factory PlafondEntity.fromJson(Map<String, dynamic> json) {
    final nested = json['plafond'];
    final source = nested is Map<String, dynamic>
        ? nested
        : (nested is Map ? Map<String, dynamic>.from(nested) : json);

    final mensuel = _asDouble(source['plafond_mensuel']);
    final spent = _asDouble(source['spent_this_month']) ?? 0;
    // Backend always sends remaining when plafond_mensuel is set.
    // If missing, derive locally: max(0, mensuel - spent).
    var remaining = _asDouble(source['remaining']);
    if (remaining == null && mensuel != null) {
      remaining = (mensuel - spent).clamp(0, double.infinity);
    }

    return PlafondEntity(
      plafondMensuel: mensuel,
      spentThisMonth: spent,
      remaining: remaining,
    );
  }

  static double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.trim().replaceAll(',', '.'));
    }
    return null;
  }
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
