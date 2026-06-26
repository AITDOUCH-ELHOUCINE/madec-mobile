import 'package:my_madec/features/notifications/domain/entities/notification_entity.dart';

abstract class NotificationsRepository {
  Future<List<NotificationEntity>> getNotifications();
  Future<int> getUnreadCount();
  Future<NotificationEntity> markAsRead(int id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(int id);
}
