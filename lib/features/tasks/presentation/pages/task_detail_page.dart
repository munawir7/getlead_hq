import 'package:flutter/material.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_card.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_comment_section.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_history_section.dart';
import 'package:getlead_hq/core/widgets/app_dropdown.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/add_comment_box.dart';


class TaskDetailPage extends StatefulWidget  {
  final TaskEntity task;

  const TaskDetailPage({super.key, required this.task});

  @override  
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

 class _TaskDetailPageState extends State<TaskDetailPage> {
   TaskEntity get task =>
    context.watch<TaskDetailProvider>().detail?.task ?? widget.task; 

   @override  
   void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
      context.read<TaskDetailProvider>().loadDetail(widget.task.id);
    });
 }

    Future<void> _update({TaskStatus? status, String? priority}) async {
  final ok = await context
      .read<TaskDetailProvider>()
      .updateTask(widget.task.id, status: status, priority: priority);
  if (!mounted) return;

  final String message;
  if (!ok) {
    message = context.read<TaskDetailProvider>().actionError ?? AppStrings.taskUpdateTryAgain;
  } else if (status != null) {
    message = AppStrings.statusChangedTo(_statusLabels[status]!);
  } else {
    message = AppStrings.priorityChangedTo(_priorityLabels[priority] ?? priority ?? '');
  }

  AppSnackBar.show(
    context,
    message,
    title: ok ? AppStrings.taskUpdated : AppStrings.taskUpdateFailed,
    isError: !ok,
    atTop: true, // near the status / priority fields that were changed
  );
}

  // The same labels as the dropdowns, so the message matches what was picked.
  static const Map<TaskStatus, String> _statusLabels = {
    TaskStatus.pending: 'Pending',
    TaskStatus.inProgress: 'In progress',
    TaskStatus.blocked: 'Blocked',
    TaskStatus.done: 'Done',
  };
  static const Map<String, String> _priorityLabels = {
    'urgent': 'Urgent',
    'high': 'High',
    'normal': 'Normal',
    'low': 'Low',
  };


  @override  
  Widget build(BuildContext context) {
    // null when the task has no description (or only spaces).
    final trimmed = task.description?.trim() ?? '';
    final String? description = trimmed.isEmpty ? null : trimmed;


       return Scaffold(
        // White like the web task popup, so white inputs and grey boxes
        // look the same as on the web.
        backgroundColor: AppColors.white,
        appBar: const AppAppBar(title: 'Task details', backgroundColor: AppColors.white, boldTitle: true),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: AppTextStyles.taskTitle,),
                const SizedBox(height: 12,),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TaskStatusBadge(status: task.status),
                    TaskPriorityBadge(priority: task.priority),
                    AppBadge(
                      label: task.category,
                      icon: Icons.push_pin_outlined, 
                      background: AppColors.mutedSurface,
                      border: AppColors.border, 
                      textColor: AppColors.textMuted),
                      if (task.isOverdue)
                        const AppBadge(
                          label: 'Overdue',
                          icon: Icons.warning_amber_rounded, 
                          background: AppColors.overdueBg, 
                          border: AppColors.overdueBorder, 
                          textColor: AppColors.overdueText)
                  ],
                ), 
                const SizedBox(height: 16,),
                // The description box is shown only when there is one.
                if (description != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.pagePadding),
                    decoration: BoxDecoration(
                      color: AppColors.mutedSurface,
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Text(description, style: AppTextStyles.taskTitle),
                  ),
                  const SizedBox(height: 16,),
                ],
                if (task.dueDate != null)
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: task.isOverdue ? AppColors.overdueText : AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          text: 'Due: ',
                          style: AppTextStyles.taskMeta,
                          children: [
                            TextSpan(
                              text: formatLongDate(task.dueDate!),
                              style: AppTextStyles.bodyStrong.copyWith(
                                color: task.isOverdue ? AppColors.overdueText : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                                const SizedBox(height: 8,),
                Text(
                  'Created by ${task.creatorName} · ${timeAgo(task.createdAt)}',
                  style: AppTextStyles.taskMeta,
                ),
                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppDropdown(
                        label: 'Status',
                        fillColor: AppColors.inputFill,
                        uppercaseLabel: false,
                        value: task.status, 
                        items: _statusLabels,
                        onChanged: (TaskStatus? s) {
                          if (s != null) _update(status: s);
                          },
                        )),
                        const SizedBox(width: 12,),
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Priority',
                            fillColor: AppColors.inputFill,
                            uppercaseLabel: false,
                            value: _priorityLabels.containsKey(task.priority)
                                ? task.priority
                                : 'normal',
                            items: _priorityLabels,
                            onChanged: (String? p) {
                              if (p != null) _update(priority: p);
                              },
                            ))
                  ],
                ), 
                const SizedBox(height: 16,),
                Consumer<TaskDetailProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const AppListSkeleton(cards: 2, rows: 2);
                    }
                    final error = provider.errorMessage;
                    if (error != null) {
                      return AppErrorView(
                        message: error,
                        onRetry: () => provider.loadDetail(widget.task.id),
                      );
                    }
                    final detail = provider.detail;
                    if (detail == null) return const SizedBox.shrink();
                    return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            TaskCommentSection(comments: detail.comments),
                            const SizedBox(height: 8),
                            AddCommentBox(taskId: widget.task.id),
                            const SizedBox(height: 16),
                            if (detail.task.status != TaskStatus.done) ...[
                              SizedBox(
                                width: double.infinity,
                                child: AppButton(
                                  
                                  backgroundColor: AppColors.primary,
                                  label: 'Mark as Complete',

                                  trailingIcon: Icons.check,
                                  onPressed: () => _update(status: TaskStatus.done),
                                 
                                       ),
                                       ),
                                       const SizedBox(height: 16),
                                ],
                                TaskHistorySection(history: detail.history),
                        ],
                     );
                  },
                ),
              ],
            ),
            

        )),
       );
  }
}

 