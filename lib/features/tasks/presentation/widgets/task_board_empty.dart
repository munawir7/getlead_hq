import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';

/// Shown instead of four empty columns when the user has no tasks at all
/// (no search, no filter): a short explanation and an "Add task" button.
class TaskBoardEmpty extends StatelessWidget {
  static const double _iconCircle = AppSizes.emptyStateIcon;

  final VoidCallback onAddTask;

  const TaskBoardEmpty({super.key, required this.onAddTask});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24, vertical: AppSpacing.s32),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: _iconCircle,
            height: _iconCircle,
            decoration: const BoxDecoration(color: AppColors.mutedSurface, shape: BoxShape.circle),
            child: const Icon(
              Icons.task_alt_rounded,
              size: AppSizes.icon2xl,
              color: AppColors.textMuted,
            ),
          ),
          AppGap.h16,
          const Text(
            AppStrings.noTasksYet,
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle,
          ),
          AppGap.h8,
          const Text(
            AppStrings.noTasksYetHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
          AppGap.h16,
          AppSecondaryButton(
            label: AppStrings.addTask,
            leadingIcon: Icons.add,
            onPressed: onAddTask,
          ),
        ],
      ),
    );
  }
}
