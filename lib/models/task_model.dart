enum TaskStatus { pending, completed, cancelled }

class Task {
  final String title;
  TaskStatus status;

  Task(this.title, {this.status = TaskStatus.pending});
}