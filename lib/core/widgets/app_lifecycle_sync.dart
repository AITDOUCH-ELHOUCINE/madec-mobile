import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/home/presentation/bloc/home_bloc.dart';
import 'package:my_madec/features/home/presentation/bloc/home_event.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_state.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_event.dart';

/// Keeps app data fresh while the user stays inside the app (no re-login needed).
class AppLifecycleSync extends StatefulWidget {
  const AppLifecycleSync({required this.child, super.key});

  final Widget child;

  @override
  State<AppLifecycleSync> createState() => _AppLifecycleSyncState();
}

class _AppLifecycleSyncState extends State<AppLifecycleSync>
    with WidgetsBindingObserver {
  Timer? _syncTimer;
  bool _isForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ServiceLocator.pushNotificationService.initialize());
      _startPeriodicSync();
      _syncAppData();
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _startPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(AppConfig.dataSyncInterval, (_) {
      if (_isForeground) _syncAppData();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isForeground = true;
      _syncAppData();
      ServiceLocator.pushNotificationService.syncToken();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _isForeground = false;
    }
  }

  void _syncAppData() {
    if (!mounted) return;

    final auth = context.read<AuthBloc>();
    if (!auth.state.isAuthenticated) return;

    context.read<AuthBloc>().add(AuthUserRefreshRequested());
    final home = context.read<HomeBloc>();
    home.add(HomeLoadRequested(silent: home.state.data != null));
    context.read<NotificationsBloc>().add(NotificationsBadgeRefreshRequested());

    context.read<CategoriesBloc>().add(const CategoriesLoadRequested(silent: true));
    final categories = context.read<CategoriesBloc>();
    final selected = categories.state.selectedCategory;
    if (selected != null) {
      categories.add(CategoryDetailLoadRequested(selected.id, silent: true));
    }

    final orders = context.read<OrdersBloc>();
    if (orders.state.orders.isNotEmpty) {
      orders.add(const OrdersLoadRequested(silent: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.isAuthenticated != current.isAuthenticated,
          listener: (_, state) {
            if (state.isAuthenticated) {
              ServiceLocator.pushNotificationService.syncToken();
              _syncAppData();
            } else {
              ServiceLocator.pushNotificationService.clearToken();
            }
          },
        ),
        BlocListener<NotificationsBloc, NotificationsState>(
          listenWhen: (previous, current) =>
              previous.unreadCount != current.unreadCount,
          listener: (_, state) {
            ServiceLocator.appBadgeService.setCount(state.unreadCount);
          },
        ),
      ],
      child: widget.child,
    );
  }
}
