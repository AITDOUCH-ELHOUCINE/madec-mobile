import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/services/app_badge_service.dart';
import 'package:my_madec/core/services/fcm_token_service.dart';
import 'package:my_madec/core/services/local_notification_service.dart';
import 'package:my_madec/core/services/notification_message_parser.dart';
import 'package:my_madec/core/security/order_id_validator.dart';
import 'package:my_madec/firebase_background_handler.dart';

/// MOB-17 / MOB-32 / MOB-34 — FCM push + local notifications + deep links.
class PushNotificationService {
  PushNotificationService({
    required FcmTokenService fcmTokenService,
    required LocalNotificationService localNotifications,
    required AppBadgeService appBadgeService,
  })  : _fcmTokenService = fcmTokenService,
        _localNotifications = localNotifications,
        _appBadgeService = appBadgeService;

  final FcmTokenService _fcmTokenService;
  final LocalNotificationService _localNotifications;
  final AppBadgeService _appBadgeService;

  /// Déclenché à la réception d'un push au premier plan — permet aux blocs
  /// (ex. NotificationsBloc) de se rafraîchir via FCM plutôt que par polling.
  void Function()? onNotificationRefreshRequested;

  GoRouter? _router;
  String? _pendingDeepLinkOrderId;
  FirebaseMessaging? _messaging;
  bool _firebaseReady = false;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;

  bool get isFirebaseReady => _firebaseReady;

  Future<void> initialize() async {
    await _localNotifications.init();
    await _localNotifications.requestPermissions();

    try {
      await Firebase.initializeApp();
      _messaging = FirebaseMessaging.instance;
      _firebaseReady = true;

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      if (!kIsWeb) {
        final settings = await _messaging!.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        debugPrint('FCM permission: ${settings.authorizationStatus}');
      }

      await _messaging!.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _foregroundSub = FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      _openedAppSub =
          FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);

      final initial = await _messaging!.getInitialMessage();
      if (initial != null) {
        _handleOpenedMessage(initial);
      }

      _tokenRefreshSub = _messaging!.onTokenRefresh.listen(onTokenRefresh);
    } catch (e) {
      debugPrint('Firebase/FCM unavailable: $e');
    }
  }

  void setRouter(GoRouter router) {
    _router = router;
    _localNotifications.onNotificationTap = _handleDeepLink;
    // Cold start: replay a deep link captured before the router was ready.
    final pending = _pendingDeepLinkOrderId;
    if (pending != null) {
      _pendingDeepLinkOrderId = null;
      router.push('/profile/orders/$pending');
    }
  }

  Future<void> syncToken() async {
    if (!_firebaseReady || _messaging == null) return;
    try {
      if (!kIsWeb) {
        final settings = await _messaging!.getNotificationSettings();
        if (settings.authorizationStatus == AuthorizationStatus.denied) {
          await _messaging!.requestPermission(
            alert: true,
            badge: true,
            sound: true,
          );
        }
      }

      final token = await _messaging!.getToken();
      if (token != null && token.isNotEmpty) {
        await onTokenRefresh(token);
        debugPrint('FCM token synced (${token.length} chars)');
      }
    } catch (e) {
      debugPrint('FCM token sync failed: $e');
    }
  }

  Future<void> onTokenRefresh(String token) async {
    try {
      await _fcmTokenService.registerToken(token);
    } catch (e) {
      debugPrint('FCM token registration failed: $e');
    }
  }

  Future<void> clearToken() async {
    try {
      await _fcmTokenService.clearToken();
    } catch (_) {}
    await _appBadgeService.clear();
    if (_firebaseReady && _messaging != null) {
      try {
        await _messaging!.deleteToken();
      } catch (_) {}
    }
  }

  /// Show a system notification (used by FCM handlers and in-app polling).
  Future<void> displaySystemNotification({
    required String title,
    required String body,
    String? orderId,
    int? badge,
  }) async {
    await _localNotifications.show(
      title: title,
      body: body,
      payload: orderId,
      badge: badge,
    );
    if (badge != null) {
      await _appBadgeService.setCount(badge);
    }
  }

  void _onForegroundMessage(RemoteMessage message) {
    final parsed = NotificationMessageParser.fromRemoteMessage(message);
    if (parsed == null) return;

    displaySystemNotification(
      title: parsed.title,
      body: parsed.body,
      orderId: parsed.orderId,
      badge: parsed.badge,
    );

    // Rafraîchissement piloté par FCM (remplace le polling agressif).
    onNotificationRefreshRequested?.call();
  }

  void _onMessageOpened(RemoteMessage message) {
    _handleOpenedMessage(message);
  }

  void _handleOpenedMessage(RemoteMessage message) {
    final parsed = NotificationMessageParser.fromRemoteMessage(message);
    if (parsed?.badge != null) {
      _appBadgeService.setCount(parsed!.badge!);
    }
    final orderId = parsed?.orderId;
    if (orderId != null && orderId.isNotEmpty) {
      _handleDeepLink(orderId);
    }
  }

  void _handleDeepLink(String? payload) {
    final orderId = OrderIdValidator.tryParse(payload);
    if (orderId == null) return;
    final router = _router;
    if (router == null) {
      // Notification tapped before the router was ready — replay in setRouter().
      _pendingDeepLinkOrderId = orderId;
      return;
    }
    router.push('/profile/orders/$orderId');
  }

  void dispose() {
    onNotificationRefreshRequested = null;
    _tokenRefreshSub?.cancel();
    _foregroundSub?.cancel();
    _openedAppSub?.cancel();
  }
}
