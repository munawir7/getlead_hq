import 'package:getlead_hq/features/tasks/domain/entities/task_comment_entity.dart';

class TaskCommentModel extends TaskCommentEntity{
  const TaskCommentModel({
    required super.id,
    required super.staffName,
    required super.comment,
    required super.createdAt
  });

  factory TaskCommentModel.fromJson(Map<String, dynamic> json){
    return TaskCommentModel(
      id: json['id'],
      staffName: json['staff_name'] ?? '', 
      comment: json['comment'], 
      createdAt: DateTime.parse(json['created_at']),
      );
  }
}