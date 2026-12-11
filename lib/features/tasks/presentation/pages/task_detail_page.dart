import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_dropdown.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/task_labels.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/add_comment_box.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_card.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_comment_section.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_history_section.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_section_card.dart';
import 'package:provider/provider.dart';

/// One task, in clear sections so it can be read at a glance:
///
///   1. Header: title and status / priority / overdue pills
///   2. Details: due date, assigned to, created by, created on, category
///   3. Description (only when there is one)
///   4. Update task: status, priority, Mark as done
///   5. Comments, 6. History (loaded from the API)
class TaskDetailPage extends StatefulWidget {
  final TaskEntity task;

  const TaskDetailPage({super.key, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  /// The loaded task when there is one, otherwise the one from the list.
  TaskEntity get _task => context.watch<TaskDetailProvider>().detail?.task ?? widget.task;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskDetailProvider>().loadDetail(widget.task.id);
    });
  }

  /// Changes the status or the priority and says how it went.
  Future<void> _update({TaskStatus? status, String? priority}) async {
    final provider = context.read<TaskDetailProvider>();
    if (provider.isUpdating) return;
    final ok = await provider.updateTask(widget.task.id, status: status, priority: priority);
    if (!mounted) return;

    final String message;
    if (!ok) {
      message = provider.actionError ?? AppStrings.taskUpdateTryAgain;
    } else if (status != null) {
      message = AppStrings.statusChangedTo(TaskLabels.status(status));
    } else {
      message = AppStrings.priorityChangedTo(TaskLabels.priority(priority ?? ''));
    }

    AppSnackBar.show(
      context,
      message,
      title: ok ? AppStrings.taskUpdated : AppStrings.taskUpdateFailed,
      isError: !ok,
      atTop: true, // near the status / priority fields that were changed
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    final description = task.description?.trim() ?? '';

    return Scaffold(
      // Light grey page, so each white section stands out.
      backgroundColor: AppColors.fieldFill,
      appBar: const AppAppBar(title: AppStrings.taskDetails),
      body: SafeArea(
        // A handful of cards: build them all at once (a lazy ListView would
        // only build the ones on screen).
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(task: task),
              AppGap.h12,
              TaskSectionCard(
                title: AppStrings.details,
                child: _Details(task: task),
              ),
              if (description.isNotEmpty) ...[
                AppGap.h12,
                TaskSectionCard(
                  title: AppStrings.description,
                  child: Text(description, style: AppTextStyles.readable),
                ),
              ],
              AppGap.h12,
              TaskSectionCard(
                title: AppStrings.updateTask,
                child: _UpdateControls(
                  task: task,
                  isBusy: context.select<TaskDetailProvider, bool>((p) => p.isUpdating),
                  onStatus: (s) => _update(status: s),
                  onPriority: (p) => _update(priority: p),
                  onComplete: () => _update(status: TaskStatus.done),
                ),
              ),
              AppGap.h12,
              _Activity(taskId: widget.task.id),
            ],
          ),
        ),
      ),
    );
  }
}

/// Title, then the status, priority and (when late) Overdue pills.
class _Header extends StatelessWidget {
  final TaskEntity task;

  const _Header({required this.task});

  @override
  Widget build(BuildContext context) {
    return TaskSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title, style: AppTextStyles.taskDetailTitle),
          AppGap.h12,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TaskStatusBadge(status: task.status),
              TaskPriorityBadge(priority: task.priority),
              if (task.isOverdue)
                const AppBadge(
                  label: AppStrings.overdue,
                  icon: Icons.warning_amber_rounded,
                  background: AppColors.overdueBg,
                  border: AppColors.overdueBorder,
                  textColor: AppColors.overdueText,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Labelled facts, one per row: due date, assigned to, created by,
/// created on and category.
class _Details extends StatelessWidget {
  final TaskEntity task;

  const _Details({required this.task});

  @override
  Widget build(BuildContext context) {
    final due = task.dueDate;
    final now = DateTime.now();
    final overdueDays = task.daysOverdue(now);

    final String? dueNote;
    final Color? dueColor;
    if (overdueDays > 0) {
      dueNote = AppStrings.overdueBy(overdueDays);
      dueColor = AppColors.overdueText;
    } else if (task.isDueToday(now)) {
      dueNote = AppStrings.dueTodayNote;
      dueColor = AppColors.dueTodayText;
    } else {
      dueNote = null;
      dueColor = null;
    }

    return Column(
      children: [
        _DetailRow(
          icon: Icons.event_outlined,
          label: AppStrings.dueDateLabel,
          value: due == null ? AppStrings.noDueDate : formatCompactDate(due),
          note: dueNote,
          accent: dueColor,
        ),
        _DetailRow(
          icon: Icons.edit_outlined,
          label: AppStrings.createdByLabel,
          value: task.creatorName.trim().isEmpty ? AppStrings.notAvailable : task.creatorName,
        ),
        _DetailRow(
          icon: Icons.schedule_outlined,
          label: AppStrings.createdOnLabel,
          value: formatCompactDate(task.createdAt),
          note: timeAgo(task.createdAt),
        ),
        _DetailRow(
          icon: Icons.sell_outlined,
          label: AppStrings.category,
          value: TaskLabels.category(task.category),
          isLast: true,
        ),
      ],
    );
  }
}

/// "📅  Due date        08 Dec 2026
///                      Overdue by 1 day"
class _DetailRow extends StatelessWidget {
  static const double _labelWidth = 104;

  final IconData icon;
  final String label;
  final String value;

  /// Small line under the value ("Overdue by 1 day", "8d ago").
  final String? note;

  /// Colour for the icon, value and note (red when overdue...).
  final Color? accent;
  final bool isLast;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.note,
    this.accent,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.iconMd, color: accent ?? AppColors.textMuted),
          AppGap.w8,
          SizedBox(
            width: _labelWidth,
            child: Text(label, style: AppTextStyles.detailLabel),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTextStyles.detailValue.copyWith(color: accent)),
                if (note != null) ...[
                  AppGap.h2,
                  Text(
                    note,
                    style: AppTextStyles.taskMeta.copyWith(
                      color: accent,
                      fontWeight: accent == null ? null : FontWeight.w600,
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

/// Status and Priority dropdowns side by side, then "Mark as done"
/// (hidden once the task is done).
class _UpdateControls extends StatelessWidget {
  final TaskEntity task;
  final ValueChanged<TaskStatus> onStatus;
  final ValueChanged<String> onPriority;
  final VoidCallback onComplete;

  /// A change is being saved: the controls wait until it is done.
  final bool isBusy;

  const _UpdateControls({
    required this.task,
    required this.isBusy,
    required this.onStatus,
    required this.onPriority,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    // An unknown priority from the server is shown as Normal.
    final priority = TaskLabels.priorityItems.containsKey(task.priority) ? task.priority : 'normal';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppDropdown<TaskStatus>(
                label: AppStrings.status,
                fillColor: AppColors.inputFill,
                uppercaseLabel: false,
                value: task.status,
                items: TaskLabels.statusItems,
                onChanged: isBusy ? null : onStatus,
              ),
            ),
            AppGap.w12,
            Expanded(
              child: AppDropdown<String>(
                label: AppStrings.priority,
                fillColor: AppColors.inputFill,
                uppercaseLabel: false,
                value: priority,
                items: TaskLabels.priorityItems,
                onChanged: isBusy ? null : onPriority,
              ),
            ),
          ],
        ),
        if (task.status != TaskStatus.done) ...[
          AppGap.h16,
          AppButton(
            label: AppStrings.markAsComplete,
            backgroundColor: AppColors.primary,
            trailingIcon: Icons.check,
            isLoading: isBusy,
            onPressed: onComplete,
          ),
        ],
      ],
    );
  }
}

/// Comments (with the comment box) and History, from the API.
/// Skeleton while loading, the error with Retry when the load failed.
class _Activity extends StatelessWidget {
  final int taskId;

  const _Activity({required this.taskId});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskDetailProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const AppListSkeleton(cards: 2, rows: 2);

        final error = provider.errorMessage;
        if (error != null) {
          return AppErrorView(message: error, onRetry: () => provider.loadDetail(taskId));
        }

        final detail = provider.detail;
        if (detail == null) return const SizedBox.shrink();

        return Column(
          children: [
            TaskSectionCard(
              title: AppStrings.commentCount(detail.comments.length),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TaskCommentSection(comments: detail.comments),
                  AppGap.h12,
                  AddCommentBox(taskId: taskId),
                ],
              ),
            ),
            AppGap.h12,
            TaskSectionCard(
              title: AppStrings.history,
              child: TaskHistorySection(history: detail.history),
            ),
          ],
        );
      },
    );
  }
}
