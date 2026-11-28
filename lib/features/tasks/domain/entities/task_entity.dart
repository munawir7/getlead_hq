enum TaskStatus {
  pending,
  inProgress,
  blocked,
  done;

  String get apiValue{
    switch (this) {
      case TaskStatus.pending:
        return 'pending';
      case TaskStatus.inProgress:
        return 'in_progress';
      case TaskStatus.blocked:
        return 'blocked';
      case TaskStatus.done:
        return 'done';
    }
  }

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

  final String creatorName;
  final DateTime createdAt;

  /// Project id (see TaskProjects), or null for "No project".
  /// The tasks API does not send it yet (backend question 1.3).
  final int? projectId;

  const TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.dueDate,
    required this.category,
    required this.assigneeName,
    required this.creatorName,
    required this.createdAt,
    this.projectId,
  });
   bool get isOverdue {
    if (dueDate == null || status == TaskStatus.done) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return dueDate!.isBefore(today);
   }
   TaskEntity copyWith({TaskStatus? status, String? priority}) {
  return TaskEntity(
    id: id,
    title: title,
    description: description,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    dueDate: dueDate,
    category: category,
    assigneeName: assigneeName,
    creatorName: creatorName,
    createdAt: createdAt,
    projectId: projectId,
    );
  }
 }