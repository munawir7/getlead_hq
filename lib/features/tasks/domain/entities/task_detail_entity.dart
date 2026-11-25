
import 'package:getlead_hq/features/tasks/domain/entities/task_comment_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_history_entity.dart';


class TaskDetailEntity {
  
    final TaskEntity task;
    final List<TaskCommentEntity> comments;
    final List<TaskHistoryEntity> history;

    const TaskDetailEntity({
      required this.task,
      required this.comments,
      required this.history
    });
  }
