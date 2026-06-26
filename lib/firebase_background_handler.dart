import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:my_madec/core/services/local_notification_service.dart';
import 'package:my_madec/core/services/notification_message_parser.dart';

/// Handles FCM when the app is in background or terminated.
/// Shows a system notification for data-only payloads; notification payloads
/// are also displayed by the OS when [google-services.json] is valid.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final parsed = NotificationMessageParser.fromRemoteMessage(message);
  if (parsed == null) return;

  await LocalNotificationService.showBackground(
    title: parsed.title,
    body: parsed.body,
    payload: parsed.orderId,
    badge: parsed.badge,
  );
}
