import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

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
  DateTime? _endTime;

  List<Map<String, dynamic>> tasks = [];

  bool get isLongBreak {
    return sessionCount == sessionsPerCycle - 1;
  }

  void startTimer(void Function() onTick, void Function() onFinish) {
    _timer?.cancel();  // NOTE: To stop/cancel any existing timer before starting new timer
    isRunning = true;

    _endTime = DateTime.now().add(Duration(seconds: remainingSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_endTime == null) return;

      final now = DateTime.now();
      remainingSeconds = _endTime!.difference(now).inSeconds;

      if (remainingSeconds <= 0) {
        remainingSeconds = 0;
        timer.cancel();
        isRunning = false;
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
    
    if (_endTime != null) {
      remainingSeconds = _endTime!.difference(DateTime.now()).inSeconds;
    }
  }

  void resetFocus() {
    _timer?.cancel();
    isRunning = false;
    
    remainingSeconds = (focusMin * 60) + focusSec;
    
    isFocus = true;
    _endTime = null;
  }

   void applyLatestSettings() {
    if (isFocus) {
      remainingSeconds = (focusMin * 60) + focusSec;
    } else {
      remainingSeconds = isLongBreak ? (longBreakMin * 60) + longBreakSec : (shortBreakMin * 60) + shortBreakSec;
    }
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
    _endTime = null;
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
    _endTime = null;
    isFocus = true;
    _endTime = null;
    resetFocus();
  }


  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('focusMin', focusMin);
    await prefs.setInt('focusSec', focusSec);

    await prefs.setInt('shortBreakMin', shortBreakMin);
    await prefs.setInt('shortBreakSec', shortBreakSec);

    await prefs.setInt('longBreakMin', longBreakMin);
    await prefs.setInt('longBreakSec', longBreakSec);

    await prefs.setInt('sessionsPerCycle', sessionsPerCycle);
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    focusMin = prefs.getInt('focusMin') ?? 25;
    focusSec = prefs.getInt('focusSec') ?? 0;

    shortBreakMin = prefs.getInt('shortBreakMin') ?? 5;
    shortBreakSec = prefs.getInt('shortBreakSec') ?? 0;

    longBreakMin = prefs.getInt('longBreakMin') ?? 30;
    longBreakSec = prefs.getInt('longBreakSec') ?? 0;

    sessionsPerCycle = prefs.getInt('sessionsPerCycle') ?? 4;
  }


  // _______________________ | FOR WATER BACKGROUND FILL | _______________________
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


  //  _______________________ | FOR SESSION TIMERS | _______________________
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