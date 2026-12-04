import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

class TaskModel extends TaskEntity{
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
  factory TaskModel.fromJson(Map<String, dynamic> json){
    return TaskModel(
      // A task without an id cannot be opened: the row is skipped.
      id: jsonInt(json['id']) ?? (throw const FormatException('Task without id')),
      title: json['title']?.toString() ?? '', 
      description: json['description']?.toString(), 
      priority: json['priority']?.toString() ?? 'normal',
      status: TaskStatus.fromApi(json['status']?.toString()),
      dueDate: DateTime.tryParse(json['due_date']?.toString() ?? ''),
      category: json['category']?.toString() ?? 'other',
      assigneeName: json['assignee_name']?.toString() ?? '',
      creatorName: json['creator_name'] ?? '',
      createdAt: parseApiDateTime(json['created_at']) ?? DateTime.now(),
    );
    }
}