import 'package:flutter/material.dart';
import 'package:habeo_app/models/notification_model.dart';
import 'package:habeo_app/services/notification_service.dart';

// ─── Icon and colour helpers ──────────────────────────────────────────────────

IconData _iconFor(NotificationType type) {
  switch (type) {
    case NotificationType.streakReminder:
      return Icons.local_fire_department;
    case NotificationType.deadlineReminder:
      return Icons.alarm;
    case NotificationType.sessionReminder:
      return Icons.timer;
  }
}

Color _accentFor(NotificationType type) {
  switch (type) {
    case NotificationType.streakReminder:
      return const Color(0xFFFF9800); // orange
    case NotificationType.deadlineReminder:
      return const Color(0xFFFF6B6B); // red
    case NotificationType.sessionReminder:
      return const Color(0xFF6C63FF); // indigo
  }
}

// ─── showTopNotification ──────────────────────────────────────────────────────
//
// Displays a floating toast at the TOP of the screen.
// The notification service calls this via navigatorKey so it works from
// anywhere in the app (including TimerController).
//
// Sound is already played by NotificationService.dispatch() before this is
// called, so we only handle the visual here.

void showTopNotification(BuildContext context, NotificationModel notif) {
  // Mark as dispatched in the service
  NotificationService.instance.markRead(notif.id);

  final accent = _accentFor(notif.type);
  final icon = _iconFor(notif.type);

  final snackBar = SnackBar(
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    dismissDirection: DismissDirection.up,
    duration: const Duration(seconds: 4),
    margin: EdgeInsets.only(
      bottom: MediaQuery.of(context).size.height - 170,
      left: 12,
      right: 12,
    ),
    content: Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1B4B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Icon badge ──
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accent, size: 20),
            ),

            const SizedBox(width: 12),

            // ── Text ──
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notif.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notif.message,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // ── Dismiss ──
            GestureDetector(
              onTap: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
              child: Icon(
                Icons.close,
                color: Colors.white.withValues(alpha: 0.5),
                size: 18,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

// ─── Global dispatch helper ───────────────────────────────────────────────────
//
// Call this instead of showTopNotification directly when you want the service
// to also log the notification in the inbox (NotificationsScreen).

void dispatchAndShow(BuildContext context, NotificationModel notif) {
  NotificationService.instance.dispatch(notif);
  showTopNotification(context, notif);
}
