import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String title;
  
  @HiveField(2)
  DateTime? dueDate;
  
  @HiveField(3)
  String priority;   

  @HiveField(4)
  String status;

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