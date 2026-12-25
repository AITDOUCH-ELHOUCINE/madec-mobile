import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/constants/storage_keys.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/payments/core/saved_cards_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';
import 'package:my_madec/features/categories/domain/catalog_scope.dart';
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
  bool _notificationsBootstrapped = false;

  static const _initialSyncDelay = Duration(milliseconds: 1200);
  static const _firebaseInitDelay = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startPeriodicSync();
      Future<void>.delayed(_initialSyncDelay, () {
        if (!mounted) return;
        _syncAppData(includeHome: false);
        _bootstrapNotifications();
      });
      Future<void>.delayed(_firebaseInitDelay, () {
        if (!mounted) return;
        unawaited(ServiceLocator.pushNotificationService.initialize());
      });
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    ServiceLocator.pushNotificationService.onNotificationRefreshRequested = null;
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
      // Reprend le polling fallback uniquement au premier plan.
      if (_notificationsBootstrapped && mounted) {
        context.read<NotificationsBloc>().add(NotificationsPollingStarted());
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _isForeground = false;
      // Suspend le polling en arrière-plan (les updates arrivent via FCM).
      if (_notificationsBootstrapped && mounted) {
        context.read<NotificationsBloc>().add(NotificationsPollingStopped());
      }
    }
  }

  void _bootstrapNotifications() {
    if (_notificationsBootstrapped) return;

    final auth = context.read<AuthBloc>();
    if (!auth.state.isAuthenticated) return;

    _notificationsBootstrapped = true;
    final bloc = context.read<NotificationsBloc>();
    bloc.add(const NotificationsLoadRequested(silent: true));
    bloc.add(NotificationsPollingStarted());

    // Un push FCM au premier plan rafraîchit immédiatement le badge/liste,
    // sans attendre le prochain cycle de polling.
    ServiceLocator.pushNotificationService.onNotificationRefreshRequested = () {
      if (!mounted) return;
      context.read<NotificationsBloc>().add(NotificationsBadgeRefreshRequested());
    };
  }

  void _syncAppData({bool includeHome = true}) {
    if (!mounted) return;

    final auth = context.read<AuthBloc>();
    if (!auth.state.isAuthenticated) return;

    context.read<AuthBloc>().add(AuthUserRefreshRequested());

    if (includeHome) {
      final home = context.read<HomeBloc>();
      home.add(HomeLoadRequested(silent: home.state.data != null));
    }

    context.read<NotificationsBloc>().add(NotificationsBadgeRefreshRequested());

    context.read<CategoriesBloc>().add(const CategoriesLoadRequested(silent: true));
    final categories = context.read<CategoriesBloc>();
    final selected = categories.state.selectedCategory;
    if (selected != null) {
      categories.add(
        CategoryDetailLoadRequested(
          selected.parentId ?? selected.id,
          scope: CatalogScope.root,
          silent: true,
        ),
      );
    }

    final orders = context.read<OrdersBloc>();
    if (orders.state.orders.isNotEmpty) {
      orders.add(const OrdersLoadRequested(silent: true));
    }
  }

  /// Nothing of the previous account may survive a logout (shared phones).
  void _clearSessionData() {
    context.read<CartBloc>().add(CartCleared());
    context.read<HomeBloc>().add(const HomeCleared());
    context.read<OrdersBloc>().add(const OrdersCleared());
    context.read<NotificationsBloc>().add(NotificationsCleared());
    SavedCardsService.instance.reset();
    unawaited(SharedPreferences.getInstance()
        .then((prefs) => prefs.remove(StorageKeys.recentSearches)));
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
              Future<void>.delayed(const Duration(milliseconds: 500), () {
                if (!mounted) return;
                unawaited(ServiceLocator.pushNotificationService.syncToken());
                _syncAppData(includeHome: false);
                _bootstrapNotifications();
              });
            } else {
              _notificationsBootstrapped = false;
              ServiceLocator.pushNotificationService.clearToken();
              _clearSessionData();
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
