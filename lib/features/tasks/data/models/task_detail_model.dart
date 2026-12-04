import 'package:getlead_hq/core/utils/json_helper.dart';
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
    // One odd comment or history row is skipped, not the whole page.
    final comments = parseRows(json['comments'], TaskCommentModel.fromJson);
    final history = parseRows(json['history'], TaskHistoryModel.fromJson);

    return TaskDetailModel(
      task: TaskModel.fromJson(json['task'] as Map<String, dynamic>),
      comments: comments, 
      history: history);
  }
}