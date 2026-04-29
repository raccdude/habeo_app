import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 1)
enum PriorityLabel {
  @HiveField(0)
  high,

  @HiveField(1)
  medium,

  @HiveField(2)
  low,
}

@HiveType(typeId: 2)
enum TaskStatus {
  @HiveField(0)
  pending,

  @HiveField(1)
  ongoing,

  @HiveField(2)
  completed,
}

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
  
  @HiveField(2)
  PriorityLabel priority;

  @HiveField(3)
  DateTime? dueDate;

  @HiveField(4)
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