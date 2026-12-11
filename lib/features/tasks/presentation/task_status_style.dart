import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

/// How each status looks in lists and screens: its dot colour (the same
/// as the web board columns) and its screen title.
extension TaskStatusStyle on TaskStatus {
  Color get dotColor => switch (this) {
    TaskStatus.pending => AppColors.dueTodayText,
    TaskStatus.inProgress => AppColors.inProgressText,
    TaskStatus.blocked => AppColors.absent,
    TaskStatus.done => AppColors.completedText,
  };

  /// Title of the status's own task screen.
  String get screenTitle => switch (this) {
    TaskStatus.pending => AppStrings.pendingTasksTitle,
    TaskStatus.inProgress => AppStrings.inProgressTasksTitle,
    TaskStatus.blocked => AppStrings.blockedTasksTitle,
    TaskStatus.done => AppStrings.doneTasksTitle,
  };
}
