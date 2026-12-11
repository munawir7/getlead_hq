/// A task's status, with the value the API uses for it.
enum TaskStatus {
  pending('pending'),
  inProgress('in_progress'),
  blocked('blocked'),
  done('done');

  const TaskStatus(this.apiValue);

  /// The value the API sends and expects ("in_progress"...).
  final String apiValue;

  /// Open work, listed under "Tasks by status" on My Tasks (each opens its
  /// own screen). Done tasks are opened from the side menu.
  static const List<TaskStatus> open = [pending, inProgress, blocked];

  /// The status for an API value; an unknown value counts as pending.
  /// Case, spaces and dashes are ignored ("In Progress", "in-progress").
  static TaskStatus fromApi(String? value) => switch (_normalise(value)) {
    'in_progress' || 'inprogress' || 'started' => TaskStatus.inProgress,
    'blocked' || 'on_hold' => TaskStatus.blocked,
    'done' || 'completed' || 'complete' || 'closed' => TaskStatus.done,
    _ => TaskStatus.pending,
  };
}

/// The task priorities the app uses, highest first.
abstract final class TaskPriority {
  static const String urgent = 'urgent';
  static const String high = 'high';
  static const String normal = 'normal';
  static const String low = 'low';

  static const List<String> values = [urgent, high, normal, low];

  /// One of [values] for an API value; an unknown value counts as normal.
  /// Case and spaces are ignored ("High", " urgent ").
  static String fromApi(String? value) => switch (_normalise(value)) {
    'urgent' || 'critical' => urgent,
    'high' => high,
    'low' => low,
    _ => normal, // "normal", "medium", missing
  };
}

/// "In Progress" / "in-progress" / " in_progress " → "in_progress".
String _normalise(String? value) =>
    (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');

/// One task from the task list or the task details.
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
  });

  /// Due before today and not done yet.
  bool get isOverdue {
    final due = dueDate;
    if (due == null || status == TaskStatus.done) return false;
    final now = DateTime.now();
    return due.isBefore(DateTime(now.year, now.month, now.day));
  }

  /// Whole days past the due date on [now] (0 when not overdue).
  int daysOverdue(DateTime now) {
    final due = dueDate;
    if (due == null || status == TaskStatus.done) return 0;
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final days = today.difference(dueDay).inDays;
    return days > 0 ? days : 0;
  }

  /// Due today and not done yet.
  bool isDueToday(DateTime now) {
    final due = dueDate;
    return due != null &&
        status != TaskStatus.done &&
        due.year == now.year &&
        due.month == now.month &&
        due.day == now.day;
  }

  /// A copy with a new status and / or priority (used for instant updates).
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
    );
  }
}
