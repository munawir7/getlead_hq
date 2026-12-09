import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_history_entity.dart';

class TaskHistoryModel extends TaskHistoryEntity {
  const TaskHistoryModel({
    required super.id,
    required super.staffName,
    required super.action,
    super.newValue,
    required super.createdAt,
  });

  factory TaskHistoryModel.fromJson(Map<String, dynamic> json) {
    return TaskHistoryModel(
      id: jsonInt(json['id']) ?? 0,
      staffName: jsonText(json['staff_name']),
      action: jsonText(json['action']),
      newValue: json['new_value']?.toString(),
      createdAt: parseApiDateTime(json['created_at']) ?? DateTime.now(),
    );
  }
}
