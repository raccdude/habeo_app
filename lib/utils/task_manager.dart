import 'package:habeo_app/models/task.dart';

class TaskManager {
  List<Task> tasks = []; // main
  List<Task> trash = []; // trash

  void addTask(Task task) {
    tasks.add(task);
  }

  void addToTrash(Task task) {
    trash.add(task);
    tasks.remove(task);
  }

  void removeTask(Task task) {
    tasks.remove(task);
  }

  void restoreTask(Task task) {
    trash.remove(task);
    tasks.add(task);
  }

  void markCompleted(Task task) {
    task.status = TaskStatus.completed;
  }

  void markOngoing(Task task) {
    task.status = TaskStatus.ongoing;
  }

  void markPending(Task task) {
    task.status = TaskStatus.pending;
  }

  void updateTaskName(Task task, {String? title}) {
    if (title != null) {
      task.title = title;
    }
  }

  // edit task

  // is completed


}

final taskManager = TaskManager();

// TaskManager manager = TaskManager()
// manager.addTask(Task(title: loc var))