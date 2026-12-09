import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_comment_entity.dart';

class TaskCommentModel extends TaskCommentEntity {
  const TaskCommentModel({
    required super.id,
    required super.staffName,
    required super.comment,
    required super.createdAt,
  });

  factory TaskCommentModel.fromJson(Map<String, dynamic> json) {
    return TaskCommentModel(
      id: jsonInt(json['id']) ?? 0,
      staffName: jsonText(json['staff_name']),
      comment: jsonText(json['comment']),
      createdAt: parseApiDateTime(json['created_at']) ?? DateTime.now(),
    );
  }
}
