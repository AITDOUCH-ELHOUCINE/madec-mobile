import 'package:firebase_messaging/firebase_messaging.dart';

class ParsedNotificationMessage {
  const ParsedNotificationMessage({
    required this.title,
    required this.body,
    this.orderId,
    this.badge,
  });

  final String title;
  final String body;
  final String? orderId;
  final int? badge;
}

class NotificationMessageParser {
  static ParsedNotificationMessage? fromRemoteMessage(RemoteMessage message) {
    return fromData(
      message.data,
      notificationTitle: message.notification?.title,
      notificationBody: message.notification?.body,
    );
  }

  static ParsedNotificationMessage? fromData(
    Map<String, dynamic> data, {
    String? notificationTitle,
    String? notificationBody,
  }) {
    final title = notificationTitle ?? data['title']?.toString();
    final body = notificationBody ?? data['body']?.toString();
    if (title == null || title.isEmpty || body == null || body.isEmpty) {
      return null;
    }

    final orderId = data['order_id']?.toString();
    final badge = _parseBadge(data['badge']);

    return ParsedNotificationMessage(
      title: normalizeCurrency(title),
      body: normalizeCurrency(body),
      orderId: orderId?.isNotEmpty == true ? orderId : null,
      badge: badge,
    );
  }

  /// La devise de l'application est le dirham: on remplace €/EUR/euro(s)
  /// éventuellement envoyés par le serveur.
  static String normalizeCurrency(String text) {
    return text
        .replaceAll(RegExp(r'\s*€'), ' DH')
        .replaceAllMapped(
          RegExp(r'(\d)\s*(euros?|EUR)\b', caseSensitive: false),
          (m) => '${m[1]} DH',
        );
  }

  static int? _parseBadge(Object? value) {
    if (value == null) return null;
    final parsed = int.tryParse(value.toString());
    return parsed != null && parsed >= 0 ? parsed : null;
  }
}
