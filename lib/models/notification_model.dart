// ─── Notification Types (per SRS §4.2.4) ──────────────────────────────────────
enum NotificationType {
  streakReminder, // REQ-44, REQ-46
  deadlineReminder, // REQ-48
  sessionReminder, // REQ-34, REQ-35
}

// ─── Notification Model ────────────────────────────────────────────────────────
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  bool isRead;
  final DateTime timestamp;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    required this.timestamp,
  });
}
