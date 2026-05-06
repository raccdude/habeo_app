import 'dart:async';
import 'package:hive/hive.dart';
import 'package:habeo_app/models/timer_model.dart';
import 'package:habeo_app/models/notification_model.dart';
import 'package:habeo_app/services/notification_service.dart';
import 'package:habeo_app/widgets/notification_popups.dart';
import 'package:habeo_app/main.dart';

class TimerController {
  TimerController._internal();
  static final TimerController instance = TimerController._internal();

  // ____________ | Default Timers | ____________
  int focusMin = 25;
  int focusSec = 0;
  int shortBreakMin = 5;
  int shortBreakSec = 0;
  int longBreakMin = 30;
  int longBreakSec = 0;

  int sessionsPerCycle = 4;
  int minShortBreak = 5;
  int maxShortBreak = 30;
  int minLongBreak = 15;
  int maxLongBreak = 45;

  int remainingSeconds = 0;
  int sessionCount = 0;
  bool isRunning = false;
  bool isFocus = true;
  Timer? _timer;
  DateTime? endTime;

  List<Map<String, dynamic>> tasks = [];

  bool get isLongBreak => sessionCount == sessionsPerCycle - 1;

  void startTimer(void Function() onTick, void Function() onFinish) {
    _timer?.cancel();
    isRunning = true;

    endTime = DateTime.now().add(Duration(seconds: remainingSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (endTime == null) return;

      final now = DateTime.now();
      remainingSeconds = endTime!.difference(now).inSeconds;

      if (remainingSeconds <= 0) {
        remainingSeconds = 0;
        timer.cancel();
        isRunning = false;

        // ── Global notification dispatch (REQ-34, REQ-35) ──────────────────
        // NotificationService plays the sound cue and stores the notification
        // in the inbox, then we show the visual toast via navigatorKey.
        try {
          NotificationService.instance.notifySessionEnd(isFocus: isFocus);

          final context = navigatorKey.currentContext;
          if (context != null) {
            final notif = NotificationModel(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              title: isFocus ? 'Focus Session Done! 🎯' : 'Break Time Over! ⏰',
              message: isFocus
                  ? 'Great work! Time for a well-deserved break.'
                  : 'Ready to focus again? Let\'s go!',
              type: NotificationType.sessionReminder,
              timestamp: DateTime.now(),
            );
            showTopNotification(context, notif);
          }
        } catch (e) {
          NotificationService.instance.notifyError(e.toString());
        }
        // ──────────────────────────────────────────────────────────────────

        onTick();
        onFinish();
        return;
      }

      onTick();
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    isRunning = false;

    if (endTime != null) {
      remainingSeconds = endTime!.difference(DateTime.now()).inSeconds;
    }
  }

  void resetFocus() {
    _timer?.cancel();
    isRunning = false;
    remainingSeconds = (focusMin * 60) + focusSec;
    isFocus = true;
    endTime = null;
  }

  void resetBreak(bool longBreak) {
    _timer?.cancel();
    isRunning = false;

    if (longBreak) {
      remainingSeconds = (longBreakMin * 60) + longBreakSec;
    } else {
      remainingSeconds = (shortBreakMin * 60) + shortBreakSec;
    }

    isFocus = false;
    endTime = null;
  }

  void nextSession() {
    sessionCount++;
    if (sessionCount >= sessionsPerCycle) {
      sessionCount = 0;
    }
  }

  void resetAll() {
    _timer?.cancel();
    isRunning = false;
    sessionCount = 0;
    endTime = null;
    isFocus = true;
    resetFocus();
  }

  void applyLatestSettings() {
    remainingSeconds = isFocus
        ? (focusMin * 60) + focusSec
        : isLongBreak
        ? (longBreakMin * 60) + longBreakSec
        : (shortBreakMin * 60) + shortBreakSec;
  }

  Future<void> saveSettings() async {
    final box = Hive.box<TimerModel>('timerBox');

    final model = TimerModel(
      focusMin: focusMin,
      focusSec: focusSec,
      shortBreakMin: shortBreakMin,
      shortBreakSec: shortBreakSec,
      longBreakMin: longBreakMin,
      longBreakSec: longBreakSec,
      remainingSeconds: remainingSeconds,
      sessionsPerCycle: sessionsPerCycle,
      sessionCount: sessionCount,
      isFocus: false,
      isRunning: false,
    );

    await box.put('timer', model);
  }

  Future<void> loadSettings() async {
    final box = Hive.box<TimerModel>('timerBox');
    final model = box.get('timer');

    if (model != null) {
      focusMin = model.focusMin;
      focusSec = model.focusSec;
      shortBreakMin = model.shortBreakMin;
      shortBreakSec = model.shortBreakSec;
      longBreakMin = model.longBreakMin;
      longBreakSec = model.longBreakSec;
      remainingSeconds = model.remainingSeconds;
      sessionsPerCycle = model.sessionsPerCycle;
      sessionCount = model.sessionCount;
      isFocus = model.isFocus;
      isRunning = model.isRunning;
      endTime = model.endTime;
    } else {
      focusMin = 25;
      focusSec = 0;
      shortBreakMin = 5;
      shortBreakSec = 0;
      longBreakMin = 30;
      longBreakSec = 0;
      sessionsPerCycle = 4;
    }
  }

  // ── Water background progress ──────────────────────────────────────────────
  double get focusProgress {
    final total = (focusMin * 60) + focusSec;
    if (total == 0) return 0;
    return 1 - (remainingSeconds / total);
  }

  double get breakProgress {
    final total = isLongBreak
        ? (longBreakMin * 60) + longBreakSec
        : (shortBreakMin * 60) + shortBreakSec;
    if (total == 0) return 0;
    return 1 - (remainingSeconds / total);
  }

  String formatTimer() {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String formatTimeStatic(int minutes, int seconds) {
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
