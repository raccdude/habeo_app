import 'package:habeo_app/models/task.dart';

class TaskManager {
  List<Task> tasks = []; // main
  List<Task> trash = []; // trash

  void addTask(Task task) {
    tasks.add(task);
  }

  void addToTrash(Task task) {
    trash.add(task);
  }

  void removeTask(Task task) {
    tasks.remove(task);
  }

  void deleteTask(Task task) {
    trash.add(task);
    tasks.remove(task);
  }

  void restoreTask(Task task) {
    trash.remove(task);
    tasks.add(task);
  }

  void markTaskCompleted(Task task) {
   task.status = 'Completed';
  }
}

final taskManager = TaskManager();