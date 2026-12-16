import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';
import 'package:my_madec/core/network/paginated_response.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';

class OrdersRemoteDataSource {
  const OrdersRemoteDataSource(this._dio);
  final Dio _dio;

  Future<PaginatedResponse<OrderEntity>> getMyOrders({
    int page = 1,
    int pageSize = 50,
    String? status,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.ordersMe,
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (status != null) 'status': status,
      },
    );
    return PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      _mapOrder,
    );
  }

  Future<OrderEntity> getOrderById(int id) async {
    final response = await _dio.get('${ApiEndpoints.orders}/$id');
    return _mapOrder(response.data as Map<String, dynamic>);
  }

  Future<List<OrderLineEntity>> getOrderLines(int orderId) async {
    final response = await _dio.get('${ApiEndpoints.orders}/$orderId/lines');
    return (response.data as List).map(_mapLine).toList();
  }

  Future<List<OrderStatusHistoryEntity>> getStatusHistory(int orderId) async {
    final response = await _dio.get('${ApiEndpoints.orders}/$orderId/status-history');
    return (response.data as List).map(_mapHistory).toList();
  }

  Future<List<OrderEntity>> createOrder({
    required List<Map<String, dynamic>> lines,
    String? notes,
    String? paymentMode,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.orders,
      data: {
        'lines': lines,
        if (notes != null) 'notes': notes,
        if (paymentMode != null) 'payment_mode': paymentMode,
      },
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => _mapOrder(e as Map<String, dynamic>)).toList();
    }
    return [_mapOrder(data as Map<String, dynamic>)];
  }

  Future<OrderEntity> cancelOrder(int orderId) async {
    final response = await _dio.patch('${ApiEndpoints.orders}/$orderId/cancel');
    return _mapOrder(response.data as Map<String, dynamic>);
  }

  OrderEntity _mapOrder(Map<String, dynamic> json) {
    final linesJson = json['lines'] as List? ?? [];
    final lineCount = (json['line_count'] as num?)?.toInt();
    final lines = linesJson.map(_mapPreviewLine).toList();

    return OrderEntity(
      id: (json['id'] as num).toInt(),
      sorderCode: json['sorder_code'] as String? ?? '#${json['id']}',
      status: _normalizeStatus(json['sorder_status'] as String? ?? 'pending'),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      dueamount: (json['dueamount'] as num?)?.toDouble(),
      blAmount: (json['bl_amount'] as num?)?.toDouble(),
      fixedtax: (json['fixedtax'] as num?)?.toDouble() ?? 0,
      paymentMode: json['payment_mode'] as String? ?? 'especes',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      lines: lines,
      lineCount: lineCount ?? (lines.isEmpty ? null : lines.length),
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

  OrderLineEntity _mapLine(dynamic raw) {
    final json = raw as Map<String, dynamic>;
    return OrderLineEntity(
      id: (json['id'] as num).toInt(),
      productCode: json['product_code'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      lineAmount: (json['line_amount'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      blQuantity: (json['bl_quantity'] as num?)?.toDouble(),
      imagePath: json['image_path'] as String? ?? json['image'] as String?,
    );
  }

  OrderStatusHistoryEntity _mapHistory(dynamic raw) {
    final json = raw as Map<String, dynamic>;
    return OrderStatusHistoryEntity(
      id: (json['id'] as num).toInt(),
      status: _normalizeStatus(json['status'] as String? ?? ''),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  static String _normalizeStatus(String raw) {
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
      case 'commande annule':
      case 'commande annulé':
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
