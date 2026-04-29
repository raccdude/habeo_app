import 'dart:async';

class TimerController {
  TimerController._internal();
  static final TimerController instance = TimerController._internal();

  //  NOTE: default timers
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

  List<Map<String, dynamic>> tasks = [];

  bool get isLongBreak {
    return sessionCount == sessionsPerCycle - 1;
  }

  void startTimer(void Function() onTick, void Function() onFinish) {
    _timer?.cancel();  // NOTE: To stop/cancel any existing timer before starting new timer
    isRunning = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds <= 0) {
        remainingSeconds = 0;
        timer.cancel();
        isRunning = false;
        onTick();
        onFinish();
        return;
      }

      remainingSeconds--;
      onTick();
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    isRunning = false;
  }

  void resetFocus() {
    _timer?.cancel();
    isRunning = false;
    remainingSeconds = (focusMin * 60) + focusSec;
    isFocus = true;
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
  }

  void nextSession() {
    sessionCount++;

    if (sessionCount >= sessionsPerCycle) {  //  NOTE: Reset after long break
      sessionCount = 0;     
    }
  }

  void resetAll() {
    _timer?.cancel();
    isRunning = false;
    sessionCount = 0;
    isFocus = true;
    resetFocus();
  }
  
  //  FOR SESSION TIMERS
  String formatTimer() {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2,'0')}:${seconds.toString().padLeft(2,'0')}';
  }

  //  FOR SETTINGS SCREEN
  String formatTimeStatic(int minutes, int seconds) {
    return '${minutes.toString().padLeft(2,'0')}:${seconds.toString().padLeft(2,'0')}';
  }
}