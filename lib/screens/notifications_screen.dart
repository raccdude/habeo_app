import 'package:flutter/material.dart';
import 'package:habeo_app/models/notification_model.dart';
import 'package:habeo_app/services/notification_service.dart';
import 'package:intl/intl.dart';

/// Notifications Screen — REQ-43, REQ-44, REQ-46, REQ-48, REQ-50
///
/// Live inbox that rebuilds whenever NotificationService dispatches a new
/// notification. Shows unread badge, supports mark-all-read and clear-all.

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService.instance;

  @override
  void initState() {
    super.initState();
    // Mark all read when user opens the screen (clears badge)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _service.markAllRead();
      if (mounted) setState(() {});
    });

    // Listen for new notifications while screen is open
    _service.notificationsStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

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
        return const Color(0xFFFF9800);
      case NotificationType.deadlineReminder:
        return const Color(0xFFFF6B6B);
      case NotificationType.sessionReminder:
        return const Color(0xFF6C63FF);
    }
  }

  String _labelFor(NotificationType type) {
    switch (type) {
      case NotificationType.streakReminder:
        return 'Streak';
      case NotificationType.deadlineReminder:
        return 'Deadline';
      case NotificationType.sessionReminder:
        return 'Session';
    }
  }

  String _timeAgo(DateTime ts) {
    final diff = DateTime.now().difference(ts);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM dd').format(ts);
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final notifs = _service.all;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Color(0xFF1E1B4B),
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1E1B4B)),
        actions: [
          if (notifs.isNotEmpty) ...[
            TextButton(
              onPressed: () {
                _service.markAllRead();
                setState(() {});
              },
              child: const Text(
                'Mark all read',
                style: TextStyle(color: Color(0xFF6C63FF), fontSize: 12),
              ),
            ),
            IconButton(
              tooltip: 'Clear all',
              icon: const Icon(Icons.delete_sweep_outlined, size: 22),
              color: const Color(0xFF6E6A8A),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Clear Notifications'),
                    content: const Text(
                      'Remove all notifications from the inbox?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B6B),
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Clear',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  _service.clearAll();
                  setState(() {});
                }
              },
            ),
          ],
        ],
      ),
      body: notifs.isEmpty ? _buildEmpty() : _buildList(notifs),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'No notifications yet',
            style: TextStyle(color: Color(0xFF6E6A8A), fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Session end, streak, and deadline\nalerts will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF6E6A8A), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<NotificationModel> notifs) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      itemCount: notifs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final n = notifs[index];
        final accent = _accentFor(n.type);
        final isUnread = !n.isRead;

        return Dismissible(
          key: ValueKey(n.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B6B).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.delete_outline, color: Color(0xFFFF6B6B)),
          ),
          onDismissed: (_) {
            _service.markRead(n.id);
            setState(() {});
          },
          child: GestureDetector(
            onTap: () {
              _service.markRead(n.id);
              setState(() {});
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUnread ? accent.withValues(alpha: 0.06) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isUnread
                      ? accent.withValues(alpha: 0.3)
                      : Colors.transparent,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon badge
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_iconFor(n.type), color: accent, size: 20),
                  ),

                  const SizedBox(width: 12),

                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Type chip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _labelFor(n.type),
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _timeAgo(n.timestamp),
                              style: const TextStyle(
                                color: Color(0xFF6E6A8A),
                                fontSize: 11,
                              ),
                            ),
                            if (isUnread) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          n.title,
                          style: TextStyle(
                            fontWeight: isUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: const Color(0xFF1E1B4B),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          n.message,
                          style: const TextStyle(
                            color: Color(0xFF6E6A8A),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
