import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';
import 'package:my_madec/features/notifications/data/models/notification_response_model.dart';

class NotificationsRemoteDataSource {
  const NotificationsRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<NotificationResponseModel>> getNotifications({
    int page = 1,
    int pageSize = 50,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.notifications,
      queryParameters: {'page': page, 'page_size': pageSize},
    );
    final json = response.data as Map<String, dynamic>;
    final list = json['items'] as List? ?? [];
    return list
        .map((e) => NotificationResponseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> getUnreadCount() async {
    final response = await _dio.get(ApiEndpoints.notificationsUnreadCount);
    final json = response.data as Map<String, dynamic>;
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<NotificationResponseModel> markAsRead(int id) async {
    final response = await _dio.patch('${ApiEndpoints.notifications}/$id/read');
    return NotificationResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> markAllAsRead() async {
    await _dio.patch(ApiEndpoints.notificationsReadAll);
  }

  Future<void> deleteNotification(int id) async {
    await _dio.delete('${ApiEndpoints.notifications}/$id');
  }
}
