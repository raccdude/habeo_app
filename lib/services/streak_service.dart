import 'package:hive_flutter/hive_flutter.dart';
import 'package:habeo_app/services/notification_service.dart';

/// StreakService — per SRS §3.6 Streak Tracking and Notification System
///
/// REQ-41: Increment streak for each consecutive day at least one task is done
/// REQ-42: Reset streak when no task completed within a day
/// REQ-43: Display current streak count
/// REQ-44: Notify when streak is about to break
/// REQ-45: Track and store longest streak
/// REQ-46: Notify on streak milestones (3, 7, 14, 30 days)
/// REQ-47: Streak increments only once per day
/// REQ-49: Reset streak at start of next day if missed
/// REQ-51: Prevent duplicate streak increments within same day

class StreakService {
  StreakService._internal();
  static final StreakService instance = StreakService._internal();

  static const String _boxName = 'streakBox';
  static const String _countKey = 'streakCount';
  static const String _longestKey = 'longestStreak';
  static const String _lastUpdateKey = 'lastUpdate';

  // Milestone days per REQ-46
  static const List<int> milestones = [3, 7, 14, 30, 60, 100];

  // ─── Getters ───────────────────────────────────────────────────────────────

  Box get _box => Hive.box(_boxName);

  int get streakCount => _box.get(_countKey, defaultValue: 0) as int;
  int get longestStreak => _box.get(_longestKey, defaultValue: 0) as int;
  DateTime? get lastUpdate {
    final raw = _box.get(_lastUpdateKey);
    return raw != null ? DateTime.parse(raw as String) : null;
  }

  // ─── Open box (call once from main) ────────────────────────────────────────

  static Future<void> init() async {
    await Hive.openBox(_boxName);
  }

  // ─── Task completion hook (REQ-41, REQ-47, REQ-51) ─────────────────────────

  Future<void> onTaskCompleted() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = lastUpdate;

    if (last != null) {
      final lastDay = DateTime(last.year, last.month, last.day);

      // REQ-51: Already incremented today — do nothing
      if (lastDay == today) return;

      // REQ-42 / REQ-49: Missed a day — reset
      final daysSinceLast = today.difference(lastDay).inDays;
      if (daysSinceLast > 1) {
        await _box.put(_countKey, 1);
        await _box.put(_lastUpdateKey, now.toIso8601String());
        return;
      }
    }

    // Increment
    final newCount = streakCount + 1;
    await _box.put(_countKey, newCount);
    await _box.put(_lastUpdateKey, now.toIso8601String());

    // Update longest streak (REQ-45)
    if (newCount > longestStreak) {
      await _box.put(_longestKey, newCount);
    }

    // REQ-46: Milestone notification
    if (milestones.contains(newCount)) {
      NotificationService.instance.notifyStreakMilestone(newCount);
    }
  }

  // ─── Daily check for streak-break warning (REQ-44) ─────────────────────────
  // Call this once per day (e.g. on app open) to warn the user if they haven't
  // completed a task yet today and the streak would reset.

  void checkStreakWarning() {
    final last = lastUpdate;
    if (last == null) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(last.year, last.month, last.day);

    // Only warn if they have an active streak and haven't completed today
    if (streakCount > 0 && lastDay != today) {
      NotificationService.instance.notifyStreakWarning(streakCount);
    }
  }

  // ─── REQ-42 / REQ-49: End-of-day reset check ─────────────────────────────
  Future<void> checkAndResetIfMissed() async {
    final last = lastUpdate;
    if (last == null) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(last.year, last.month, last.day);

    if (today.difference(lastDay).inDays > 1) {
      await _box.put(_countKey, 0);
    }
  }
}
