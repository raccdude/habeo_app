import 'package:hive/hive.dart';

part 'task.g.dart';

enum PriorityLabel {high, medium, low}
enum TaskStatus {pending, ongoing, completed}

String formatEnum(Enum value) {
  final name = value.name;
  return name[0].toUpperCase() + name.substring(1);
}

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String title;
  PriorityLabel priority; 
  DateTime? dueDate;
  TaskStatus status;

  @HiveField(5)
  DateTime createdAt;
  
  Task({
    required this.id,
    required this.title, 
    required this.priority, 
    this.dueDate,
    required this.status,
    required this.createdAt
  });
}