class NotificationEntity {
  const NotificationEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.data,
    required this.isRead,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final String title;
  final String body;
  final String type;
  final String? data;
  final bool isRead;
  final DateTime createdAt;
}
