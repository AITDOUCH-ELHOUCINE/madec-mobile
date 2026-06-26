import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// MOB-33 — System notifications (foreground, background, badge on tray icon).
class LocalNotificationService {
  LocalNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const channelId = 'my_madec_orders';
  static const channelName = 'Commandes';

  static int _notificationId() =>
      DateTime.now().millisecondsSinceEpoch.remainder(100000);

  Future<void> init() async {
    if (_initialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: _onTap,
    );

    await _ensureAndroidChannel(_plugin);

    _initialized = true;
  }

  static Future<void> _ensureAndroidChannel(
    FlutterLocalNotificationsPlugin plugin,
  ) async {
    final androidPlugin = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: 'Notifications commandes et alertes My Madec',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      ),
    );
  }

  Future<void> requestPermissions() async {
    await init();

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    final iosPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  void Function(String? payload)? onNotificationTap;

  void _onTap(NotificationResponse response) {
    onNotificationTap?.call(response.payload);
  }

  Future<void> show({
    required String title,
    required String body,
    String? payload,
    int? badge,
  }) async {
    if (!_initialized) return;

    await _plugin.show(
      _notificationId(),
      title,
      body,
      _details(badge: badge),
      payload: payload,
    );
  }

  Future<void> showOrderStatus({
    required String title,
    required String body,
    String? orderId,
    int? badge,
  }) =>
      show(title: title, body: body, payload: orderId, badge: badge);

  NotificationDetails _details({int? badge}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Notifications commandes et alertes My Madec',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        visibility: NotificationVisibility.private,
        category: AndroidNotificationCategory.message,
        number: badge,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        badgeNumber: badge,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  /// Called from the FCM background isolate (no singleton state).
  @pragma('vm:entry-point')
  static Future<void> showBackground({
    required String title,
    required String body,
    String? payload,
    int? badge,
  }) async {
    final plugin = FlutterLocalNotificationsPlugin();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await plugin.initialize(
      const InitializationSettings(android: android),
    );
    await _ensureAndroidChannel(plugin);

    await plugin.show(
      _notificationId(),
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: 'Notifications commandes et alertes My Madec',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          visibility: NotificationVisibility.private,
          category: AndroidNotificationCategory.message,
          number: badge,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      ),
      payload: payload,
    );
  }
}
