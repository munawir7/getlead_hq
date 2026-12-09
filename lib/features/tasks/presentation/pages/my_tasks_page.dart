import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_search_field.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';
import 'package:getlead_hq/features/home/presentation/home_tab_reselect.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/add_task_page.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/task_detail_page.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/priority_filter_menu.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/status_filter_menu.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_board_empty.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_board_skeleton.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_search_result.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_status_column.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_summary_card.dart';
import 'package:provider/provider.dart';

/// My Tasks tab: title, four summary tiles, search, filters and the task
/// board (the web's four status columns, stacked for the phone).
class MyTasksPage extends StatefulWidget {
  const MyTasksPage({super.key});

  @override
  State<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends State<MyTasksPage> with HomeTabReselect {
  @override
  int get homeTab => HomeProvider.myTasksTab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TasksProvider>().loadTasks();
    });
  }

  @override
  Future<String?> refreshTab() async {
    // A failed load shows its own error (with Retry) instead of the board.
    await context.read<TasksProvider>().loadTasks();
    return null;
  }

  Future<void> _openAddTask() async {
    // Creating a task reloads the list (and so the tiles) by itself.
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddTaskPage()));
  }

  Future<void> _openTask(TaskEntity task) async {
    final tasks = context.read<TasksProvider>();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskDetailPage(task: task)));
    tasks.loadTasks(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final tasksProvider = context.watch<TasksProvider>();
    // Skeletons until the first data arrives (also during the opening
    // frame, before the first load has started). A pull to refresh keeps
    // the tasks on screen.
    final tasksLoading = !tasksProvider.hasLoaded && tasksProvider.errorMessage == null;

    // Uses the app's page background, the same as the Assets page.
    return Padding(
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      child: RefreshIndicator(
        key: refreshKey,
        onRefresh: handleRefresh,
        child: SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          // Scrolling the results hides the keyboard.
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PageHeader(
                taskCount: tasksLoading ? null : tasksProvider.tasks.length,
                onAddTask: _openAddTask,
              ),
              AppGap.h16,
              _SummaryTiles(tasksLoading: tasksLoading),
              AppGap.h16,
              AppSearchField(
                hintText: AppStrings.searchTasks,
                initialValue: tasksProvider.searchText,
                onChanged: tasksProvider.search,
              ),
              AppGap.h16,
              const _Filters(),
              AppGap.h16,
              _TaskBoard(
                isLoading: tasksLoading,
                onRetry: handleRefresh,
                onTapTask: _openTask,
                onAddTask: _openAddTask,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "My Tasks  12 tasks" and the "+ Add task" button.
class _PageHeader extends StatelessWidget {
  /// Null while the tasks are loading (no count shown).
  final int? taskCount;
  final VoidCallback onAddTask;

  const _PageHeader({required this.taskCount, required this.onAddTask});

  @override
  Widget build(BuildContext context) {
    final count = taskCount;
    return Row(
      children: [
        // Title and count wrap to two lines on narrow screens instead of
        // pushing the button off-screen.
        Expanded(
          child: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              const Text(AppStrings.myTasksTitle, style: AppTextStyles.pageTitle),
              if (count != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(AppStrings.taskCount(count), style: AppTextStyles.pageCount),
                ),
            ],
          ),
        ),
        AppGap.w8,
        FilledButton.icon(
          onPressed: onAddTask,
          icon: const Icon(Icons.add, size: 18),
          label: const Text(AppStrings.addTask),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rowRadius)),
          ),
        ),
      ],
    );
  }
}

/// Overdue, Due today, In progress and Completed tiles, all counted from
/// the task list like the web (so they always agree with the board).
/// Equal-height rows that grow with the font size, instead of a fixed
/// aspect ratio that overflows with large system text.
class _SummaryTiles extends StatelessWidget {
  final bool tasksLoading;

  const _SummaryTiles({required this.tasksLoading});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksProvider>();

    return AppTwoColumnGrid(
      children: [
        TaskSummaryCard(
          label: AppStrings.overdueTile,
          count: tasks.overdueCount,
          caption: AppStrings.overdueCaption,
          backgroundColor: AppColors.overdueBg,
          borderColor: AppColors.overdueBorder,
          textColor: AppColors.overdueText,
          isLoading: tasksLoading,
        ),
        TaskSummaryCard(
          label: AppStrings.dueTodayTile,
          count: tasks.dueTodayCount,
          caption: AppStrings.dueTodayCaption,
          backgroundColor: AppColors.dueTodayBg,
          borderColor: AppColors.dueTodayBorder,
          textColor: AppColors.dueTodayText,
          isLoading: tasksLoading,
        ),
        TaskSummaryCard(
          label: AppStrings.inProgressTile,
          count: tasks.inProgressCount,
          caption: AppStrings.inProgressCaption,
          backgroundColor: AppColors.inProgressBg,
          borderColor: AppColors.inProgressBorder,
          textColor: AppColors.inProgressText,
          isLoading: tasksLoading,
        ),
        TaskSummaryCard(
          label: AppStrings.completedTile,
          count: tasks.doneCount,
          caption: AppStrings.completedCaption,
          backgroundColor: AppColors.completedBg,
          borderColor: AppColors.completedBorder,
          textColor: AppColors.completedText,
          isLoading: tasksLoading,
        ),
      ],
    );
  }
}

/// Status and Priority filters in one row with equal widths, and
/// "Clear all" once a filter is picked (like the web).
class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Expanded(child: StatusFilterMenu()),
            AppGap.w8,
            Expanded(child: PriorityFilterMenu()),
          ],
        ),
        if (provider.hasActiveFilters)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: provider.clearFilters,
              child: const Text(AppStrings.clearAll, style: AppTextStyles.bodyMuted),
            ),
          ),
      ],
    );
  }
}

/// The board: skeleton, error with Retry, "no results", or the four
/// status columns (an empty column shows "—").
class _TaskBoard extends StatelessWidget {
  final bool isLoading;
  final Future<void> Function() onRetry;
  final ValueChanged<TaskEntity> onTapTask;
  final VoidCallback onAddTask;

  const _TaskBoard({
    required this.isLoading,
    required this.onRetry,
    required this.onTapTask,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const TaskBoardSkeleton();

    final provider = context.watch<TasksProvider>();
    final error = provider.errorMessage;
    if (error != null) return AppErrorView(message: error, onRetry: onRetry);

    // No tasks at all (nothing searched or filtered): one friendly message.
    final query = provider.searchQuery;
    if (provider.totalCount == 0 && query.isEmpty && !provider.hasActiveFilters) {
      return TaskBoardEmpty(onAddTask: onAddTask);
    }

    // While searching: how many tasks match, or one clear message instead
    // of four empty columns.
    if (query.isNotEmpty && provider.tasks.isEmpty) return TaskNoResults(query: query);

    return Column(
      children: [
        if (query.isNotEmpty)
          TaskSearchCount(count: provider.tasks.length, query: query)
        else if (provider.hasActiveFilters)
          TaskFilterCount(shown: provider.tasks.length, total: provider.totalCount),
        for (final entry in provider.tasksByStatus.entries)
          TaskStatusColumn(status: entry.key, tasks: entry.value, onTapTask: onTapTask),
      ],
    );
  }
}
