enum NotificationKind { newMatch, newMessage }

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.relatedUserId,
    this.threadId,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? relatedUserId;
  final String? threadId;
}
