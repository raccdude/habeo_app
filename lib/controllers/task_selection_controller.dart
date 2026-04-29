import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/utils/task_manager.dart';

class TaskSelectionController extends ChangeNotifier {
  static final instance = TaskSelectionController._internal();
  TaskSelectionController._internal();

  final List<Task> _selectedTasks = [];
  List<Task> get tasks => List.unmodifiable(_selectedTasks);

  Task? get currentTask {
    for (final t in _selectedTasks) {
      if (t.status == TaskStatus.ongoing) return t;
    }
    return null;
  }

  void setTasks(List<Task> newTasks) {
    _selectedTasks
      ..clear()
      ..addAll(newTasks.where((t) => t.status != TaskStatus.completed));

    notifyListeners();
  }

  void completeTask(Task task) {
    taskManager.markTaskCompleted(task);
    notifyListeners();
  }

  void clearTasks() {
    _selectedTasks.clear();
    notifyListeners();
  }

  void startSession() {
    for (final task in _selectedTasks) {
      if (task.status == TaskStatus.pending) {
        task.status = TaskStatus.ongoing;
      }
    }

    notifyListeners();
  }
}