import 'package:getlead_hq/features/tasks/data/models/task_comment_model.dart';
import 'package:getlead_hq/features/tasks/data/models/task_history_model.dart';
import 'package:getlead_hq/features/tasks/data/models/task_model.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';


class TaskDetailModel extends TaskDetailEntity {
  const TaskDetailModel({
    required super.task,
    required super.comments,
    required super.history
  });

  factory TaskDetailModel.fromJson(Map<String, dynamic> json){
    final comments = (json['comments'] as List? ?? [])
    .map((c)=> TaskCommentModel.fromJson(c))
    .toList();
    final history = (json['history'] as List? ?? [])
    .map((h)=> TaskHistoryModel.fromJson(h))
    .toList();

    return TaskDetailModel(
      task: TaskModel.fromJson(json['task']), 
      comments: comments, 
      history: history);
  }
}