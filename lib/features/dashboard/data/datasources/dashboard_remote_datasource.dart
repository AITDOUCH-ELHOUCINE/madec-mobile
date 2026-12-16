import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';
import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/products/data/mappers/product_mapper.dart';

class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._dio);
  final Dio _dio;

  Future<DashboardEntity> getDashboard() async {
    final response = await _dio.get(ApiEndpoints.dashboard);
    final json = response.data as Map<String, dynamic>;

    final userJson = json['user'] as Map<String, dynamic>;
    final plafondJson = json['plafond'] as Map<String, dynamic>? ?? {};
    final ordersJson = json['recent_orders'] as List? ?? [];
    final bannersJson = json['banners'] as List? ?? [];
    final newArrivalsJson = json['new_arrivals'] as List? ?? [];
    final frequentJson = json['frequent_products'] as List? ?? [];
    final catalogJson = json['mobile_catalog'] as List? ?? [];

    return DashboardEntity(
      user: AuthUserEntity(
        id: (userJson['id'] as num).toInt(),
        email: userJson['email'] as String?,
        matricule: userJson['matricule'] as String?,
        firstName: (userJson['full_name'] as String?)?.split(' ').first,
        lastName: (userJson['full_name'] as String?)?.split(' ').skip(1).join(' '),
        role: userJson['role'] as String? ?? 'acheteur',
        paymentMode: userJson['payment_mode'] as String? ?? 'especes',
        plafondMensuel: _asDouble(userJson['plafond_mensuel']) ??
            _asDouble(userJson['plafondMensuel']) ??
            _asDouble(plafondJson['plafond_mensuel']) ??
            _asDouble(plafondJson['remaining']) ??
            _asDouble(plafondJson['solde']),
      ),
      plafond: PlafondEntity.fromJson({
        ...plafondJson,
        if (userJson['plafond_mensuel'] != null)
          'plafond_mensuel':
              plafondJson['plafond_mensuel'] ?? userJson['plafond_mensuel'],
      }),
      recentOrders: ordersJson.map(_mapOrder).toList(),
      banners: bannersJson.map(_mapBanner).toList(),
      newArrivals: newArrivalsJson
          .map((e) => ProductMapper.fromMobileJson(e as Map<String, dynamic>))
          .toList(),
      frequentProducts: frequentJson
          .map((e) => ProductMapper.fromMobileJson(e as Map<String, dynamic>))
          .toList(),
      unreadNotifications: (json['unread_notifications'] as num?)?.toInt() ?? 0,
      mobileCatalog: catalogJson.whereType<Map<String, dynamic>>().toList(),
    );
  }

  OrderEntity _mapOrder(dynamic raw) {
    final json = raw as Map<String, dynamic>;
    final linesJson = json['lines'] as List? ?? [];
    final lineCount = (json['line_count'] as num?)?.toInt() ?? linesJson.length;
    final lines = linesJson.map(_mapPreviewLine).toList();

    return OrderEntity(
      id: (json['id'] as num).toInt(),
      sorderCode: json['sorder_code'] as String? ?? '',
      status: _normalizeOrderStatus(
        json['sorder_status'] as String? ?? 'pending',
      ),
      amount: (json['dueamount'] as num?)?.toDouble() ?? 0,
      dueamount: (json['dueamount'] as num?)?.toDouble() ?? 0,
      blAmount: (json['bl_amount'] as num?)?.toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      lines: lines,
      lineCount: lineCount,
    );
  }

  OrderLineEntity _mapPreviewLine(dynamic raw) {
    final json = raw as Map<String, dynamic>;
    return OrderLineEntity(
      productCode: json['product_code'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      imagePath: json['image_path'] as String? ?? json['image'] as String?,
    );
  }

  BannerEntity _mapBanner(dynamic raw) {
    final json = raw as Map<String, dynamic>;
    return BannerEntity(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      imagePath: json['image_path'] as String? ?? json['image'] as String?,
      linkUrl: json['link_url'] as String?,
      position: (json['position'] as num?)?.toInt() ?? 0,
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

  static String _normalizeOrderStatus(String raw) {
    var status = raw.trim().toLowerCase();
    // "Commande récupérée", "Commande livrée"... -> keep the last word.
    if (status.startsWith('commande ')) {
      status = status.substring('commande '.length).trim();
    }
    switch (status) {
      case 'canceled':
      case 'annule':
      case 'annulé':
      case 'annulee':
      case 'annulée':
        return 'cancelled';
      case 'livre':
      case 'livree':
      case 'livré':
      case 'livrée':
      case 'recupere':
      case 'recuperee':
      case 'récupéré':
      case 'récupérée':
        return 'delivered';
      default:
        return status;
    }
  }
}
