import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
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
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
      backgroundColor: ok ? AppColors.completedBg : AppColors.overdueBg,
      content: Text(
        ok
            ? 'Updated'
            : context.read<TaskDetailProvider>().actionError ??
                'Could not update task. Please try again.',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: ok ? AppColors.completedText : AppColors.overdueText,
        ),
      ),
    ),
  );
}


  @override  
  Widget build(BuildContext context) {
    final hasDesctription =
       task.description != null && task.description!.isNotEmpty;


       return Scaffold(
        appBar: const AppAppBar(title: 'Task details'),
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
                    _statusBadge(task.status),
                    _priorityBadge(task.priority),
                    AppBadge(
                      label: task.category,
                      icon: Icons.push_pin_outlined, 
                      background: AppColors.fieldFill, 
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
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.pagePadding),
                  decoration: BoxDecoration(
                    color: AppColors.fieldFill,
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: Text(
                    hasDesctription ? task.description! : 'No description',
                    style: AppTextStyles.taskTitle
                  ),
                ),
                const SizedBox(height: 16,),
                if (task.dueDate != null)
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: task.isOverdue ? AppColors.overdueText : AppColors.textMuted,

                    ), 
                    const SizedBox(width: 6,),
                    const Text('Due: ', style: AppTextStyles.taskMeta,),
                    
                    Text(
                      _formatDate(task.dueDate!),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: task.isOverdue ? AppColors.overdueText : AppColors.primary
                      ),
                    )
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
                        value: task.status, 
                        items: const {
                          TaskStatus.pending: 'Pending',
                          TaskStatus.inProgress: 'Active',
                          TaskStatus.blocked: 'Blocked',
                          TaskStatus.done: 'Done'
                        }, 
                        onChanged: (TaskStatus? s) {
                          if (s != null) _update(status: s);
                          },
                        )),
                        const SizedBox(width: 12,),
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Priority', 
                            value: const ['urgent', 'high', 'normal', 'low']
                                           .contains(task.priority)
                                         ? task.priority
                                         : 'normal',
                            items: const {
                              'urgent': 'Urgent',
                              'high': 'High',
                              'normal': 'Normal',
                              'low': 'Low'
                            }, 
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
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (provider.errorMessage != null) {
                      return Text(provider.errorMessage!);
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
  Widget _statusBadge(TaskStatus status){
    switch (status) {
      case TaskStatus.pending:
       return const AppBadge(
        label: 'Pending',
        background: AppColors.dueTodayBg, 
        border: AppColors.dueTodayBorder, 
        textColor: AppColors.dueTodayText);
      case TaskStatus.inProgress:
       return const AppBadge(
        label: 'In Progress', 
        background: AppColors.inProgressBg, 
        border: AppColors.inProgressBorder, 
        textColor: AppColors.inProgressText);
      case TaskStatus.blocked:
        return const AppBadge(
          label: 'Blocked',
          background: AppColors.overdueBg, 
          border: AppColors.overdueBorder, 
          textColor: AppColors.overdueText);

      case TaskStatus.done:

        return const AppBadge(
          label: 'Done', 
          background: AppColors.completedBg, 
          border: AppColors.completedBorder, 
          textColor: AppColors.completedText);
    }
  }
  Widget _priorityBadge(String priority){
    switch (priority) {
      case 'urgent':
        return const AppBadge(
          label: 'Urgent',
          background: AppColors.overdueBg,
          border: AppColors.overdueBorder,
          textColor: AppColors.overdueText,
        );
      case 'high':
       return const AppBadge(
        label: 'High', 
        background: AppColors.dueTodayBg, 
        border: AppColors.dueTodayBorder, 
        textColor: AppColors.dueTodayText);

      case 'low':
       return const AppBadge(
        label: 'Low', 
        background: AppColors.completedBg, 
        border: AppColors.completedBorder, 
        textColor: AppColors.completedText);
        default:
          return const AppBadge(
            label: 'Normal',
            background: AppColors.inProgressBg, 
            border: AppColors.inProgressBorder, 
            textColor: AppColors.inProgressText); 


        
    }
  }


 
  String _formatDate(DateTime date) {
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
}

 