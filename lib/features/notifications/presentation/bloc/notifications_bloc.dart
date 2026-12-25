import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/features/notifications/domain/entities/notification_entity.dart';
import 'package:my_madec/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(this._repository) : super(const NotificationsState()) {
    on<NotificationsLoadRequested>(_onLoad);
    on<NotificationsMarkReadRequested>(_onMarkRead);
    on<NotificationsMarkAllReadRequested>(_onMarkAllRead);
    on<NotificationsDeleteRequested>(_onDelete);
    on<NotificationsUnreadCountUpdated>(_onUnreadCountUpdated);
    on<NotificationsBadgeRefreshRequested>(_onBadgeRefresh);
    on<NotificationsPollingStarted>(_onStartPolling);
    on<NotificationsPollingStopped>(_onStopPolling);
    on<NotificationsCleared>((event, emit) {
      _pollTimer?.cancel();
      _pollTimer = null;
      emit(const NotificationsState());
    });
  }

  final NotificationsRepository _repository;
  Timer? _pollTimer;
  int? _lastSystemNotificationId;

  Future<void> _syncBadge(int count) async {
    await ServiceLocator.appBadgeService.setCount(count);
  }

  Future<void> _onLoad(
    NotificationsLoadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    if (!event.silent) {
      emit(state.copyWith(isLoading: true, errorMessage: null));
    }
    try {
      final notifications = await _repository.getNotifications();
      final unreadCount = await _repository.getUnreadCount();
      emit(state.copyWith(
        isLoading: false,
        notifications: notifications,
        unreadCount: unreadCount,
      ));
      await _syncBadge(unreadCount);
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  Future<void> _onBadgeRefresh(
    NotificationsBadgeRefreshRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final previous = state.unreadCount;
      final count = await _repository.getUnreadCount();

      if (count > previous) {
        final notifications = await _repository.getNotifications();
        emit(state.copyWith(notifications: notifications, unreadCount: count));
        await _syncBadge(count);
        await _showLatestUnreadSystemNotification(notifications, count);
      } else if (count != previous) {
        emit(state.copyWith(unreadCount: count));
        await _syncBadge(count);
      }
    } catch (_) {
      // Ignore transient polling errors.
    }
  }

  Future<void> _showLatestUnreadSystemNotification(
    List<NotificationEntity> notifications,
    int badge,
  ) async {
    final unread =
        notifications.where((notification) => !notification.isRead).toList();
    if (unread.isEmpty) return;

    final latest = unread.first;
    if (latest.id == _lastSystemNotificationId) return;
    _lastSystemNotificationId = latest.id;

    final orderId = _orderIdFromData(latest.data);

    await ServiceLocator.pushNotificationService.displaySystemNotification(
      title: latest.title,
      body: latest.body,
      orderId: orderId,
      badge: badge,
    );
  }

  void _onStartPolling(
    NotificationsPollingStarted event,
    Emitter<NotificationsState> emit,
  ) {
    _pollTimer?.cancel();
    // Filet de sécurité (fallback) : les mises à jour temps réel arrivent via FCM
    // (voir PushNotificationService.onNotificationRefreshRequested). Ce polling ne
    // tourne qu'au premier plan et est suspendu en arrière-plan (AppLifecycleSync).
    _pollTimer = Timer.periodic(AppConfig.orderStatusPollInterval, (_) {
      add(NotificationsBadgeRefreshRequested());
    });
  }

  void _onStopPolling(
    NotificationsPollingStopped event,
    Emitter<NotificationsState> emit,
  ) {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _onMarkRead(
    NotificationsMarkReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final updated = await _repository.markAsRead(event.id);
      final notifications = state.notifications
          .map((n) => n.id == updated.id ? updated : n)
          .toList();
      final unreadCount = notifications.where((n) => !n.isRead).length;
      emit(state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
      ));
      await _syncBadge(unreadCount);
    } catch (e) {
      emit(state.copyWith(errorMessage: ApiErrorMapper.fromException(e)));
    }
  }

  Future<void> _onMarkAllRead(
    NotificationsMarkAllReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await _repository.markAllAsRead();
      final notifications = state.notifications
          .map(
            (n) => NotificationEntity(
              id: n.id,
              userId: n.userId,
              title: n.title,
              body: n.body,
              type: n.type,
              data: n.data,
              isRead: true,
              createdAt: n.createdAt,
            ),
          )
          .toList();
      emit(state.copyWith(notifications: notifications, unreadCount: 0));
      await _syncBadge(0);
    } catch (e) {
      emit(state.copyWith(errorMessage: ApiErrorMapper.fromException(e)));
    }
  }

  Future<void> _onDelete(
    NotificationsDeleteRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await _repository.deleteNotification(event.id);
      final notifications =
          state.notifications.where((n) => n.id != event.id).toList();
      final unreadCount = notifications.where((n) => !n.isRead).length;
      emit(state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
      ));
      await _syncBadge(unreadCount);
    } catch (e) {
      emit(state.copyWith(errorMessage: ApiErrorMapper.fromException(e)));
    }
  }

  void _onUnreadCountUpdated(
    NotificationsUnreadCountUpdated event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(unreadCount: event.count));
    _syncBadge(event.count);
  }

  String? _orderIdFromData(String? data) {
    if (data == null || data.isEmpty) return null;
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) {
        return decoded['order_id']?.toString();
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
