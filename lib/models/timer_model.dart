import 'package:hive/hive.dart';

part 'timer_model.g.dart';

@HiveType(typeId: 3)
class TimerModel extends HiveObject {
  @HiveField(0)
  int focusMin;

  @HiveField(1)
  int focusSec;

  @HiveField(2)
  int shortBreakMin;

  @HiveField(3)
  int shortBreakSec;

  @HiveField(4)
  int longBreakMin;

  @HiveField(5)
  int longBreakSec;

  @HiveField(6)
  int remainingSeconds;

  @HiveField(7)
  int sessionsPerCycle;

  @HiveField(8)
  int sessionCount;

  @HiveField(9)
  bool isFocus;

  @HiveField(10)
  bool isRunning;

  @HiveField(11)
  DateTime? endTime;

  TimerModel({
    required this.focusMin,
    required this.focusSec,
    required this.shortBreakMin,
    required this.shortBreakSec,
    required this.longBreakMin,
    required this.longBreakSec,
    required this.remainingSeconds,
    required this.sessionsPerCycle,
    required this.sessionCount,
    required this.isFocus,
    required this.isRunning,
    this.endTime,
  });
}