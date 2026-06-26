import 'package:equatable/equatable.dart';
import 'package:my_madec/features/notifications/domain/entities/notification_entity.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.isLoading = false,
    this.errorMessage,
    this.notifications = const [],
    this.unreadCount = 0,
  });

  final bool isLoading;
  final String? errorMessage;
  final List<NotificationEntity> notifications;
  final int unreadCount;

  NotificationsState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<NotificationEntity>? notifications,
    int? unreadCount,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, notifications, unreadCount];
}
