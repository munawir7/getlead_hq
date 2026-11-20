enum TaskStatus {
  pending,
  inProgress,
  blocked,
  done;

  static TaskStatus fromApi(String? value){
    switch (value) {
      case 'in_progress':
        return TaskStatus.inProgress;

      case 'blocked':
        return TaskStatus.blocked;
      case 'done':
        return TaskStatus.done;
      default:
        return TaskStatus.pending;

    }
  }
}

 class TaskEntity {
  final int id;
  final String title;
  final String? description;
  final String priority;
  final TaskStatus status;
  final DateTime? dueDate;
  final String category;
  final String assigneeName;

  const TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.dueDate,
    required this.category,
    required this.assigneeName
  
  });
 }