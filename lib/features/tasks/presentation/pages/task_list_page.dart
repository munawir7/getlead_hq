import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/navigation/navigation.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_loader.dart';
import 'package:getlead_hq/core/widgets/app_search_field.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/task_labels.dart';
import 'package:getlead_hq/features/tasks/presentation/task_status_style.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_card.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_search_result.dart';
import 'package:provider/provider.dart';

/// One status's tasks on their own screen (Pending, In progress, Blocked,
/// or Done from the side menu):
///
///   ←  Pending tasks
///   [ Search pending tasks...      ]
///   (All) (Urgent) (High) (Normal) (Low)
///   12 tasks
///   [task card]
///   [task card] …
///
/// The cards are built only as they scroll into view, so hundreds of tasks
/// stay smooth. Search and the priority chips work on this screen only.
class TaskListPage extends StatefulWidget {
  final TaskStatus status;

  const TaskListPage({super.key, required this.status});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  String _query = '';

  /// Chosen priority chip; null = All.
  String? _priority;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tasks = context.read<TasksProvider>();
      if (!tasks.hasLoaded) tasks.loadTasks();
    });
  }

  Future<void> _refresh() => context.read<TasksProvider>().loadTasks();

  Future<void> _openTask(TaskEntity task) async {
    final tasks = context.read<TasksProvider>();
    await AppNavigation.openTaskDetail(context, task);
    // A changed status moves the task to another screen.
    tasks.loadTasks(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.status;
    final provider = context.watch<TasksProvider>();
    final error = provider.errorMessage;
    final total = provider.countFor(status);
    final shown = provider.tasksWithStatus(status, query: _query, priority: _priority);
    final query = _query.trim();

    return Scaffold(
      appBar: AppAppBar(title: status.screenTitle),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            if (!provider.hasLoaded)
              SliverFillRemaining(
                hasScrollBody: false,
                child: error == null
                    ? const Center(child: AppLoader())
                    : Padding(
                        padding: const EdgeInsets.all(AppSizes.pagePadding),
                        child: AppErrorView(message: error, onRetry: _refresh),
                      ),
              )
            else if (total == 0)
              SliverPadding(
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                sliver: SliverToBoxAdapter(child: _NoTasks(status: status)),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.pagePadding,
                  AppSizes.pagePadding,
                  AppSizes.pagePadding,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppSearchField(
                        hintText: AppStrings.searchStatusTasks(TaskLabels.status(status)),
                        initialValue: _query,
                        onChanged: (value) => setState(() => _query = value),
                      ),
                      AppGap.h12,
                      _PriorityChips(
                        selected: _priority,
                        onSelected: (p) => setState(() => _priority = p),
                      ),
                      AppGap.h12,
                      if (query.isNotEmpty)
                        TaskSearchCount(count: shown.length, query: query)
                      else if (_priority != null)
                        TaskFilterCount(shown: shown.length, total: total)
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                          child: Text(AppStrings.taskCount(total), style: AppTextStyles.bodyMuted),
                        ),
                    ],
                  ),
                ),
              ),
              if (shown.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                  sliver: SliverToBoxAdapter(
                    child: query.isNotEmpty
                        ? TaskNoResults(query: query)
                        : const Padding(
                            padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
                            child: Text(
                              AppStrings.noFilterResults,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMuted,
                            ),
                          ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    0,
                    AppSizes.pagePadding,
                    AppSizes.pagePadding,
                  ),
                  sliver: SliverList.builder(
                    itemCount: shown.length,
                    itemBuilder: (_, i) =>
                        TaskCard(task: shown[i], onTap: () => _openTask(shown[i])),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// (All) (Urgent) (High) (Normal) (Low), scrolling sideways if needed.
class _PriorityChips extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _PriorityChips({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final options = <String?>[null, ...TaskLabels.priorities];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final p in options) ...[
            ChoiceChip(
              label: Text(p == null ? AppStrings.allPriorities : TaskLabels.priority(p)),
              selected: selected == p,
              onSelected: (_) => onSelected(p),
              showCheckmark: false,
              backgroundColor: AppColors.white,
              selectedColor: AppColors.primary,
              labelStyle: selected == p ? AppTextStyles.chipLabelSelected : AppTextStyles.chipLabel,
              side: BorderSide(color: selected == p ? AppColors.primary : AppColors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radius)),
            ),
            AppGap.w8,
          ],
        ],
      ),
    );
  }
}

/// "No pending tasks" (or "No done tasks") with a short hint.
class _NoTasks extends StatelessWidget {
  static const double _iconCircle = AppSizes.emptyStateIcon;

  final TaskStatus status;

  const _NoTasks({required this.status});

  @override
  Widget build(BuildContext context) {
    final isDone = status == TaskStatus.done;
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
            child: Icon(
              isDone ? Icons.task_alt_rounded : Icons.inbox_outlined,
              size: AppSizes.icon2xl,
              color: status.dotColor,
            ),
          ),
          AppGap.h16,
          Text(
            AppStrings.noStatusTasks(TaskLabels.status(status)),
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle,
          ),
          AppGap.h8,
          Text(
            isDone ? AppStrings.noDoneTasksHint : AppStrings.noStatusTasksHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}
