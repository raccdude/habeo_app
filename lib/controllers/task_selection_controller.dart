import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskSelectionController extends ChangeNotifier {
  static final instance = TaskSelectionController._internal();
  TaskSelectionController._internal();

  final List<Task> _tasks = [];
  List<Task> get tasks => List.unmodifiable(_tasks);

  Task? get currentTask {
    try {
      return _tasks.firstWhere((t) => t.status == TaskStatus.pending);
    } catch (_) {
      return null;
    }
  }

  void setTasks(List<String> titles) {
    _tasks
      ..clear()
      ..addAll(titles.map((t) => Task(t)));

    notifyListeners();
  }

  void completeTask(Task task) {
    task.status = TaskStatus.completed;
    notifyListeners();
  }

  void cancelTask(Task task) {
    task.status = TaskStatus.cancelled;
    notifyListeners();
  }

  void undoTask(Task task) {
    task.status = TaskStatus.pending;
    notifyListeners();
  }

  void clearTasks() {
    _tasks.clear();
    notifyListeners();
  }
}