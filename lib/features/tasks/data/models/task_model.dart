import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

/// A task read from the API's JSON.
class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    required super.description,
    required super.priority,
    required super.status,
    required super.dueDate,
    required super.category,
    required super.assigneeName,
    required super.creatorName,
    required super.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      // A task without an id cannot be opened: the row is skipped.
      id: jsonInt(json['id']) ?? (throw const FormatException('Task without id')),
      title: jsonText(json['title']),
      description: json['description']?.toString(),
      priority: TaskPriority.fromApi(json['priority']?.toString()),
      status: TaskStatus.fromApi(json['status']?.toString()),
      dueDate: DateTime.tryParse(jsonText(json['due_date'])),
      category: json['category']?.toString() ?? 'other',
      assigneeName: jsonText(json['assignee_name']),
      creatorName: jsonText(json['creator_name']),
      createdAt: parseApiDateTime(json['created_at']) ?? DateTime.now(),
    );
  }
}
