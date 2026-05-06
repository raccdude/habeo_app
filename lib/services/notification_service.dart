import 'dart:async';
import 'package:flutter/services.dart';
import 'package:habeo_app/models/notification_model.dart';

/// Global Notification Service (Singleton)
///
/// Per SRS §3.6 – Streak Tracking and Notification System:
///   REQ-44: Notify when streak is about to break
///   REQ-46: Notify on streak milestones (3, 7, 14, 30 days)
///   REQ-48: Send notifications for approaching task deadlines
///   REQ-50: Display error message if notification fails
///   REQ-34: Track duration of each session and notify users when it ends
///   REQ-35: Notify users to take break sessions after a focus session
///
/// Per SRS §3.7.2 – User Settings:
///   REQ-55: Allow users to enable or disable notification settings

class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  // ─── In-memory store ───────────────────────────────────────────────────────
  final List<NotificationModel> _notifications = [];

  // ─── Settings (mirrors REQ-55) ─────────────────────────────────────────────
  bool notificationsEnabled = true;
  bool streakRemindersEnabled = true;
  bool deadlineAlertsEnabled = true;
  bool sessionAlertsEnabled = true;

  // ─── Stream so the badge and NotificationsScreen react live ────────────────
  final StreamController<List<NotificationModel>> _streamController =
      StreamController<List<NotificationModel>>.broadcast();

  Stream<List<NotificationModel>> get notificationsStream =>
      _streamController.stream;

  List<NotificationModel> get all =>
      List.unmodifiable(_notifications.reversed.toList());

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ─── Core dispatch ─────────────────────────────────────────────────────────

  /// Adds a notification, plays a sound cue, and broadcasts to listeners.
  /// Respects per-type toggle settings per REQ-55.
  void dispatch(NotificationModel notif) {
    if (!notificationsEnabled) return;

    // Per-type gating
    switch (notif.type) {
      case NotificationType.streakReminder:
        if (!streakRemindersEnabled) return;
        break;
      case NotificationType.deadlineReminder:
        if (!deadlineAlertsEnabled) return;
        break;
      case NotificationType.sessionReminder:
        if (!sessionAlertsEnabled) return;
        break;
    }

    _notifications.add(notif);
    _streamController.add(all.toList());
    _playSound(notif.type);
  }

  // ─── Convenience factories ──────────────────────────────────────────────────

  /// REQ-34 / REQ-35: Session ended notification
  void notifySessionEnd({required bool isFocus}) {
    dispatch(NotificationModel(
      id: _uid(),
      title: isFocus ? 'Focus Session Done! 🎯' : 'Break Time Over! ⏰',
      message: isFocus
          ? 'Great work! Time for a well-deserved break.'
          : 'Ready to focus again? Let\'s go!',
      type: NotificationType.sessionReminder,
      timestamp: DateTime.now(),
    ));
  }

  /// REQ-41 / REQ-44: Streak warning (no task completed today)
  void notifyStreakWarning(int currentStreak) {
    dispatch(NotificationModel(
      id: _uid(),
      title: 'Streak at Risk! 🔥',
      message:
          'You haven\'t completed a task today. Your $currentStreak-day streak will reset at midnight!',
      type: NotificationType.streakReminder,
      timestamp: DateTime.now(),
    ));
  }

  /// REQ-46: Streak milestone reached
  void notifyStreakMilestone(int streakCount) {
    dispatch(NotificationModel(
      id: _uid(),
      title: 'Streak Milestone! 🏆',
      message: 'Incredible! You\'ve maintained a $streakCount-day streak. Keep it up!',
      type: NotificationType.streakReminder,
      timestamp: DateTime.now(),
    ));
  }

  /// REQ-48: Approaching task deadline
  void notifyDeadlineApproaching(String taskTitle, DateTime dueDate) {
    final diff = dueDate.difference(DateTime.now());
    final label = diff.inHours < 1
        ? 'less than an hour'
        : diff.inHours < 24
            ? '${diff.inHours} hours'
            : '${diff.inDays} day(s)';

    dispatch(NotificationModel(
      id: _uid(),
      title: 'Deadline Approaching ⚠️',
      message: '"$taskTitle" is due in $label.',
      type: NotificationType.deadlineReminder,
      timestamp: DateTime.now(),
    ));
  }

  /// REQ-50: Notification failure fallback (called by caller on catch)
  void notifyError(String reason) {
    // Always added regardless of enabled toggle so user sees it
    _notifications.add(NotificationModel(
      id: _uid(),
      title: 'Notification Error',
      message: 'A notification could not be sent: $reason',
      type: NotificationType.sessionReminder,
      timestamp: DateTime.now(),
    ));
    _streamController.add(all.toList());
  }

  // ─── Read management ────────────────────────────────────────────────────────

  void markAllRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    _streamController.add(all.toList());
  }

  void markRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      _streamController.add(all.toList());
    }
  }

  void clearAll() {
    _notifications.clear();
    _streamController.add([]);
  }

  // ─── Sound cue (REQ-34 / REQ-35) ───────────────────────────────────────────
  //
  // Uses Flutter's built-in HapticFeedback + SystemSound so no extra package
  // is needed and it works completely offline (SRS §2.1 offline-first).
  // Different patterns distinguish notification types for the user.

  void _playSound(NotificationType type) {
    try {
      switch (type) {
        case NotificationType.sessionReminder:
          // Double click – "session boundary" feel
          HapticFeedback.mediumImpact();
          Future.delayed(const Duration(milliseconds: 120), () {
            HapticFeedback.mediumImpact();
          });
          SystemSound.play(SystemSoundType.click);
          break;

        case NotificationType.streakReminder:
          // Heavy single impact – "achievement" feel
          HapticFeedback.heavyImpact();
          SystemSound.play(SystemSoundType.click);
          break;

        case NotificationType.deadlineReminder:
          // Rapid triple – "urgent" feel
          HapticFeedback.lightImpact();
          Future.delayed(const Duration(milliseconds: 80), () {
            HapticFeedback.lightImpact();
            Future.delayed(const Duration(milliseconds: 80), () {
              HapticFeedback.heavyImpact();
            });
          });
          SystemSound.play(SystemSoundType.alert);
          break;
      }
    } catch (_) {
      // Sound/haptic failure is non-fatal — app continues per REQ-50 spirit
    }
  }

  // ─── Deadline poller ────────────────────────────────────────────────────────
  // REQ-48: Runs every 30 min to check upcoming deadlines.
  // Call startDeadlinePolling() once from main() after opening Hive boxes.

  Timer? _deadlineTimer;

  void startDeadlinePolling(List<Function()> taskProviders) {
    _deadlineTimer?.cancel();
    _deadlineTimer = Timer.periodic(const Duration(minutes: 30), (_) {
      for (final provider in taskProviders) {
        provider();
      }
    });
  }

  void stopDeadlinePolling() => _deadlineTimer?.cancel();

  // ─── Helpers ───────────────────────────────────────────────────────────────
  String _uid() => DateTime.now().microsecondsSinceEpoch.toString();

  void dispose() {
    _streamController.close();
    _deadlineTimer?.cancel();
  }
}
