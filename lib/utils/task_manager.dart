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

  void restoreTask(Task task) {
    trash.remove(task);
    tasks.add(task);
  }

  // edit task

  // is completed


}

final taskManager = TaskManager();

// TaskManager manager = TaskManager()
// manager.addTask(Task(title: loc var))