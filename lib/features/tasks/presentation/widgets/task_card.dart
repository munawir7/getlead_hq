import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/core/widgets/app_initials_avatar.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

/// Task card exactly like the web board:
///
///   Test in progress task
///   ● High                              (MC)
///   25 Nov 2026
///
/// White with a light border. The status is not repeated on the card,
/// because the card already sits inside its status column.
class TaskCard extends StatelessWidget {
  static const double _avatarRadius = AppSizes.avatarRadiusSm;

  final TaskEntity task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dueDate = task.dueDate;
    final radius = BorderRadius.circular(AppSizes.rowRadius);
    final footer = dueDate == null ? '' : formatCompactDate(dueDate);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
      child: Material(
        // The fill lives on the Material, so the card is truly white
        // (a shadow inside a transparent box made it look grey before).
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.cardPadding + AppSpacing.s2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: AppTextStyles.taskTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                AppGap.h12,
                // The badge takes all the free width (aligned left), so the
                // avatar always sits at the card's right edge, in one straight
                // line on every card, whatever the badge length.
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TaskPriorityBadge(priority: task.priority),
                      ),
                    ),
                    AppGap.w8,
                    AppInitialsAvatar(
                      initials: getWordInitials(task.assigneeName),
                      radius: _avatarRadius,
                      fontSize: AppSizes.avatarFontSm,
                      backgroundColor: AppColors.avatarMutedBg,
                      textColor: AppColors.avatarMutedText,
                    ),
                  ],
                ),
                // Due date, e.g. "25 Nov 2026".
                if (footer.isNotEmpty) ...[
                  AppGap.h8,
                  Text(
                    footer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.taskMeta,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "● High" pill in the web colours. Shared by the task card and details.
class TaskPriorityBadge extends StatelessWidget {
  final String priority;

  const TaskPriorityBadge({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    final (label, background, text) = switch (priority) {
      'urgent' => (
        AppStrings.priorityUrgent,
        AppColors.priorityUrgentBg,
        AppColors.priorityUrgentText,
      ),
      'high' => (AppStrings.priorityHigh, AppColors.priorityHighBg, AppColors.priorityHighText),
      'low' => (AppStrings.priorityLow, AppColors.priorityLowBg, AppColors.priorityLowText),
      _ => (AppStrings.priorityNormal, AppColors.priorityNormalBg, AppColors.priorityNormalText),
    };
    return AppBadge(
      label: label,
      background: background,
      border: background,
      textColor: text,
      showDot: true,
    );
  }
}

/// "● Pending" pill with a dot, like the web task details.
class TaskStatusBadge extends StatelessWidget {
  final TaskStatus status;

  const TaskStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, background, text) = switch (status) {
      TaskStatus.pending => (
        AppStrings.statusPending,
        AppColors.priorityHighBg,
        AppColors.priorityHighText,
      ),
      TaskStatus.inProgress => (
        AppStrings.statusInProgressBadge,
        AppColors.priorityNormalBg,
        AppColors.priorityNormalText,
      ),
      TaskStatus.blocked => (
        AppStrings.statusBlocked,
        AppColors.priorityUrgentBg,
        AppColors.priorityUrgentText,
      ),
      TaskStatus.done => (AppStrings.statusDone, AppColors.completedBg, AppColors.completedText),
    };
    return AppBadge(
      label: label,
      background: background,
      border: background,
      textColor: text,
      showDot: true,
    );
  }
}
