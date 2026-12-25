import 'package:equatable/equatable.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => [];
}

class NotificationsLoadRequested extends NotificationsEvent {
  const NotificationsLoadRequested({this.silent = false});

  final bool silent;

  @override
  List<Object?> get props => [silent];
}

class NotificationsMarkReadRequested extends NotificationsEvent {
  const NotificationsMarkReadRequested(this.id);
  final int id;
  @override
  List<Object?> get props => [id];
}

class NotificationsMarkAllReadRequested extends NotificationsEvent {}

class NotificationsDeleteRequested extends NotificationsEvent {
  const NotificationsDeleteRequested(this.id);
  final int id;
  @override
  List<Object?> get props => [id];
}

class NotificationsUnreadCountUpdated extends NotificationsEvent {
  const NotificationsUnreadCountUpdated(this.count);
  final int count;
  @override
  List<Object?> get props => [count];
}

class NotificationsBadgeRefreshRequested extends NotificationsEvent {}

class NotificationsPollingStarted extends NotificationsEvent {}

class NotificationsPollingStopped extends NotificationsEvent {}

/// Drops the previous user's notifications at logout.
class NotificationsCleared extends NotificationsEvent {}
