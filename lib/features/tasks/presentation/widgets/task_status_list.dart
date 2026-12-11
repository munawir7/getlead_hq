import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/task_labels.dart';
import 'package:getlead_hq/features/tasks/presentation/task_status_style.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_card.dart';

/// "Tasks by status" on My Tasks: one section per open status with its
/// first [previewCount] tasks. "View all" opens the status's own screen,
/// so the home page stays short however many tasks there are.
///
///   ● Pending   12                View all ›
///   [task card]
///   [task card]
///   [task card]
///   [ View all 12 tasks ]
class TaskStatusList extends StatelessWidget {
  /// Tasks shown per status on the home page.
  static const int previewCount = 3;

  /// Tasks of a status; null while loading (shimmering sections).
  final List<TaskEntity> Function(TaskStatus status)? tasksFor;
  final ValueChanged<TaskStatus> onOpen;
  final ValueChanged<TaskEntity> onTapTask;

  const TaskStatusList({
    super.key,
    required this.tasksFor,
    required this.onOpen,
    required this.onTapTask,
  });

  @override
  Widget build(BuildContext context) {
    final tasksFor = this.tasksFor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(AppStrings.tasksByStatus, style: AppTextStyles.sectionTitle),
        AppGap.h12,
        for (final status in TaskStatus.open)
          tasksFor == null
              ? const _LoadingSection()
              : _StatusSection(
                  status: status,
                  tasks: tasksFor(status),
                  onOpen: () => onOpen(status),
                  onTapTask: onTapTask,
                ),
      ],
    );
  }
}

/// White card: header, up to three task cards and "View all N tasks".
class _StatusSection extends StatelessWidget {
  final TaskStatus status;
  final List<TaskEntity> tasks;
  final VoidCallback onOpen;
  final ValueChanged<TaskEntity> onTapTask;

  const _StatusSection({
    required this.status,
    required this.tasks,
    required this.onOpen,
    required this.onTapTask,
  });

  @override
  Widget build(BuildContext context) {
    final count = tasks.length;
    final preview = tasks.take(TaskStatusList.previewCount);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
      padding: const EdgeInsets.fromLTRB(AppSizes.cardPadding, AppSpacing.s8, AppSpacing.s4, 0),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.legendDot,
                height: AppSizes.legendDot,
                decoration: BoxDecoration(color: status.dotColor, shape: BoxShape.circle),
              ),
              AppGap.w8,
              // Name and count take the free space; the name shortens with
              // "…" only if the screen is really narrow.
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        TaskLabels.status(status),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sectionTitle,
                      ),
                    ),
                    AppGap.w8,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s8,
                        vertical: AppSpacing.s2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mutedSurface,
                        borderRadius: BorderRadius.circular(AppSizes.radius),
                      ),
                      child: Text('$count', style: AppTextStyles.bodyStrong),
                    ),
                  ],
                ),
              ),
              if (count > 0)
                TextButton(
                  onPressed: onOpen,
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(AppStrings.viewAll, style: AppTextStyles.semiBold),
                      Icon(Icons.chevron_right_rounded, size: AppSizes.iconMd),
                    ],
                  ),
                )
              else
                // Keeps the header the same height as with the button.
                const SizedBox(height: AppSizes.compactButtonHeight),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.cardPadding - AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (count == 0)
                  const Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.s16),
                    child: Text(AppStrings.noTasksInStatus, style: AppTextStyles.bodyMuted),
                  )
                else ...[
                  for (final task in preview) TaskCard(task: task, onTap: () => onTapTask(task)),
                  if (count > TaskStatusList.previewCount)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                      child: OutlinedButton(
                        onPressed: onOpen,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.dark,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSizes.rowRadius),
                          ),
                        ),
                        child: Text(AppStrings.viewAllTasks(count)),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A shimmering section the same shape as a real one.
class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: AppSizes.gridSpacing),
      child: AppShimmer(
        child: AppSkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppSkeletonBox(
                    width: AppSizes.legendDot,
                    height: AppSizes.skeletonTextSm,
                    radius: AppSizes.legendDot / 2,
                  ),
                  AppGap.w8,
                  AppSkeletonBox(width: AppSizes.skeletonMedium, height: AppSizes.skeletonTextLg),
                  Spacer(),
                  AppSkeletonBox(width: AppSizes.skeletonShort, height: AppSizes.skeletonTextLg),
                ],
              ),
              AppGap.h16,
              AppSkeletonBox(height: AppSizes.skeletonRow),
              AppGap.h12,
              AppSkeletonBox(height: AppSizes.skeletonRow),
            ],
          ),
        ),
      ),
    );
  }
}
