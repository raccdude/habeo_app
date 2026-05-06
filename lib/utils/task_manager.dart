import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/services/notification_service.dart';
import 'package:habeo_app/services/streak_service.dart';
import 'package:hive/hive.dart';

class TaskManager {
  final _tasksBox = Hive.box<Task>('tasksBox');
  final _trashBox = Hive.box<Task>('trashBox');

  List<Task> get tasks => _tasksBox.values.toList();
  List<Task> get trash => _trashBox.values.toList();

  Future<void> addTask(Task task) async {
    await _tasksBox.put(task.id, task);
  }

  Future<void> moveToTrash(Task task) async {
    await _tasksBox.delete(task.id);
    await _trashBox.put(task.id, task);
  }

  Future<void> restoreTask(Task task) async {
    await _tasksBox.put(task.id, task);
    await _trashBox.delete(task.id);
  }

  Future<void> permanentlyDelete(Task task) async {
    await _trashBox.delete(task.id);
  }

  Future<void> markTaskCompleted(Task task) async {
    task.status = TaskStatus.completed;
    await task.save();
    // REQ-41: Fire streak increment on every task completion
    await StreakService.instance.onTaskCompleted();
  }

  // ─── REQ-48: Check for approaching deadlines and dispatch notifications ────
  //
  // Call this periodically (e.g. from NotificationService.startDeadlinePolling)
  // or manually after loading tasks. Fires a deadline notification for any
  // non-completed task whose due date is within the next 24 hours.

  void checkDeadlines() {
    final now = DateTime.now();
    final service = NotificationService.instance;

    for (final task in tasks) {
      if (task.status == TaskStatus.completed) continue;
      if (task.dueDate == null) continue;

      final diff = task.dueDate!.difference(now);

      // Notify if due within 24h but not already past
      if (diff.inSeconds > 0 && diff.inHours <= 24) {
        service.notifyDeadlineApproaching(task.title, task.dueDate!);
      }
    }
  }
}

final taskManager = TaskManager();
