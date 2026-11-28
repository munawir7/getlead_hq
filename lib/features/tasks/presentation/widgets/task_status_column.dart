import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'task_card.dart';

extension TaskStatusColumnX on TaskStatus {
  /// Column titles exactly as on the web board.
  String get columnLabel => switch (this) {
        TaskStatus.pending => 'Pending',
        TaskStatus.inProgress => 'In progress',
        TaskStatus.blocked => 'Blocked',
        TaskStatus.done => 'Done',
      };

  Color get dotColor => switch (this) {
        TaskStatus.pending => AppColors.dueTodayText,
        TaskStatus.inProgress => AppColors.inProgressText,
        TaskStatus.blocked => AppColors.absent,
        TaskStatus.done => AppColors.completedText,
      };
}

/// One board column: "● Pending      4" followed by its task cards,
/// or "—" when no task matches.
class TaskStatusColumn extends StatelessWidget {
  final TaskStatus status;
  final List<TaskEntity> tasks;
  final ValueChanged<TaskEntity> onTapTask;

  const TaskStatusColumn({
    super.key,
    required this.status,
    required this.tasks,
    required this.onTapTask,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.cardPadding, AppSizes.cardPadding, AppSizes.cardPadding, 2),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.legendDot,
                height: AppSizes.legendDot,
                decoration: BoxDecoration(color: status.dotColor, shape: BoxShape.circle),
              ),
              AppGap.w8,
              Expanded(child: Text(status.columnLabel, style: AppTextStyles.sectionTitle)),
              Text('${tasks.length}', style: AppTextStyles.bodyMuted),
            ],
          ),
          AppGap.h12,
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSizes.cardPadding),
              child: Text('—', style: AppTextStyles.bodyMuted),
            )
          else
            for (final task in tasks)
              TaskCard(key: ValueKey(task.id), task: task, onTap: () => onTapTask(task)),
        ],
      ),
    );
  }
}
