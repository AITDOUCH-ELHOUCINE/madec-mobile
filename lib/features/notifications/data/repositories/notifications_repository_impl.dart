import 'package:my_madec/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:my_madec/features/notifications/domain/entities/notification_entity.dart';
import 'package:my_madec/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({required NotificationsRemoteDataSource remote})
      : _remote = remote;

  final NotificationsRemoteDataSource _remote;

  @override
  Future<List<NotificationEntity>> getNotifications() async {
    final models = await _remote.getNotifications();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<int> getUnreadCount() => _remote.getUnreadCount();

  @override
  Future<NotificationEntity> markAsRead(int id) async {
    final model = await _remote.markAsRead(id);
    return model.toEntity();
  }

  @override
  Future<void> markAllAsRead() => _remote.markAllAsRead();

  @override
  Future<void> deleteNotification(int id) => _remote.deleteNotification(id);
}
