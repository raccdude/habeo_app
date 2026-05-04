enum NotificationType { streakReminder, deadlineReminder, sessionReminder }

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

// Mock Data for Testing
List<NotificationModel> mockNotifs = [
  NotificationModel(
    id: '1',
    title: 'Habeo Streak!',
    message: '3 days and counting! Keep focusing.',
    type: NotificationType.streakReminder,
    timestamp: DateTime.now(),
  ),
  NotificationModel(
    id: '2',
    title: 'Session Active',
    message: 'Your study session is still running.',
    type: NotificationType.sessionReminder,
    timestamp: DateTime.now(),
  ),
];
