import 'dart:async';

class TimerController {
  TimerController._internal();
  static final TimerController instance = TimerController._internal();

  int focusMinutes = 25;
  int shortBreakMinutes = 5;
  int longBreakMinutes = 15;
  int remainingSeconds = 0;
  int cycle = 0;
  bool isRunning = false;
  bool isFocus = true;
  Timer? _timer;

  List<Map<String, dynamic>> tasks = [];

  void startTimer(void Function() onTick, void Function() onFinish) {
    _timer?.cancel();  // NOTE: To stop/cancel any existing timer before starting new timer
    isRunning = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        onTick();
      } else {
        remainingSeconds = 0;
        timer.cancel();
        isRunning = false;
        onTick();
        onFinish();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    isRunning = false;
  }

  void resetFocus() {
    _timer?.cancel();
    isRunning = false;
    remainingSeconds = focusMinutes * 60;
    isFocus = true;
  }

  void resetBreak(bool longBreak) {
    _timer?.cancel();
    isRunning = false;
    remainingSeconds = (longBreak ? longBreakMinutes : shortBreakMinutes) * 60;
    isFocus = false;
  }

  void nextCycle() {
    cycle++;
    if (cycle > 3) {
      cycle = 0;  // NOTE: If cycle becomes higher than 3, cycle resets back to 0
    }
  }

  void resetAll() {
    _timer?.cancel();
    isRunning = false;
    cycle = 0;
    isFocus = true;
    resetFocus();
  }
  
  String formatTimer() {
    int minutes = remainingSeconds ~/ 60;  // NOTE: Returns integer = minutes
    int seconds = remainingSeconds % 60;  // NOTE: Returns remainder = seconds

    return '${minutes.toString().padLeft(2,'0')}:${seconds.toString().padLeft(2,'0')}';
  }
}