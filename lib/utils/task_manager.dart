//import 'package:flutter/material.dart'; // tempo debug
import 'package:habeo_app/models/task.dart';
import 'package:hive/hive.dart';

class TaskManager {
  final _tasksBox = Hive.box<Task>('tasksBox'); // main db
  final _trashBox = Hive.box<Task>('trashBox'); // trash db

  List<Task> get tasks => _tasksBox.values.toList();
  List<Task> get trash => _trashBox.values.toList();

  Future<void> addTask(Task task) async {
    await _tasksBox.put(task.id, task);
    //debugPrint('ADDING TASK: ${task.title}');
  }

  Future<void> moveToTrash(Task task) async {
    await _tasksBox.delete(task.id);
    await _trashBox.put(task.id, task);
    //debugPrint('MOVING TO TRASH: ${task.title}');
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
  }
}

final taskManager = TaskManager();