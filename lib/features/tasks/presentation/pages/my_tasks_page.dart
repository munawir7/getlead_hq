import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/task_detail_page.dart';

import '../widgets/task_summary_card.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:provider/provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/dashboard_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/add_task_page.dart';
import '../widgets/task_board_skeleton.dart';
import '../widgets/task_status_column.dart';
import 'package:getlead_hq/core/widgets/app_search_field.dart';
import '../widgets/priority_filter_menu.dart';
import '../widgets/project_filter_menu.dart';
import '../widgets/status_filter_menu.dart';

class MyTasksPage extends StatefulWidget {
  const MyTasksPage({super.key});

  @override
  State<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends State<MyTasksPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      
      context.read<DashboardProvider>().loadSummary();
      context.read<TasksProvider>().loadTasks();  
    });
  }
  Future<void> _onRefresh() async {
    await Future.wait([
      context.read<DashboardProvider>().loadSummary(),
      context.read<TasksProvider>().loadTasks(),
    ]);
  }
  Future<void> _openAddTask() async {
  await Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const AddTaskPage()),
  );
  if (!mounted) return;
  context.read<DashboardProvider>().loadSummary();
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final summary = dashboard.summary;
    final tasksProvider = context.watch<TasksProvider>();
    // Skeletons until the first data arrives (also during the opening
    // frame, before the first load has started). A pull to refresh keeps
    // the tasks on screen.
    final summaryLoading = summary == null && dashboard.errorMessage == null;
    final tasksLoading = !tasksProvider.hasLoaded && tasksProvider.errorMessage == null;
   // Uses the app's page background, the same as the Assets page.
   return Padding(
    padding: const EdgeInsets.all(AppSizes.pagePadding),
    child: RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Title and count wrap to two lines on narrow screens
                // instead of pushing the button off-screen.
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      const Text(AppStrings.myTasks, style: AppTextStyles.pageTitle),
                      if (!tasksLoading)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            AppStrings.taskCount(tasksProvider.tasks.length),
                            style: AppTextStyles.pageCount,
                          ),
                        ),
                    ],
                  ),
                ),
                AppGap.w8,
                FilledButton.icon(
                  onPressed: _openAddTask,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(AppStrings.addTask),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.rowRadius),
                    ),
                  ),
                ),
              ],
            ),
            AppGap.h16,
            // Equal-height rows that grow with the font size, instead of a
            // fixed aspect ratio that overflows with large system text.
            AppTwoColumnGrid(
              children: [
                TaskSummaryCard(
                  label: 'OVERDUE', 
                  count: summary?.tasksOverdue ?? 0,
                  caption: 'Past due', 
                  backgroundColor: AppColors.overdueBg, 
                  borderColor: AppColors.overdueBorder, 
                  textColor: AppColors.overdueText,
                  isLoading: summaryLoading,
                  ),
                  TaskSummaryCard(
                    label: 'DUE TODAY', 
                    count: tasksProvider.dueTodayCount, 
                    caption: 'Due today', 
                    backgroundColor: AppColors.dueTodayBg, 
                    borderColor: AppColors.dueTodayBorder, 
                    textColor: AppColors.dueTodayText,
                    isLoading: tasksLoading),
                  TaskSummaryCard(
                    label: 'IN PROGRESS',
                    count: tasksProvider.inProgressCount,
                    caption: 'Being worked',
                    backgroundColor: AppColors.inProgressBg,
                    borderColor: AppColors.inProgressBorder,
                    textColor: AppColors.inProgressText,
                    isLoading: tasksLoading,
                  ),
                  TaskSummaryCard(
                    label: 'COMPLETED',
                    count: summary?.tasksCompletedWeek?? 0,
                    caption: 'Marked done',
                    backgroundColor: AppColors.completedBg,
                    borderColor: AppColors.completedBorder,
                    textColor: AppColors.completedText,
                    isLoading: summaryLoading,
                  ),
              ],
              ),
              AppGap.h16,
              AppSearchField(
                hintText: 'Search tasks...',
                 onChanged: tasksProvider.search),
              AppGap.h16,
              Consumer<TasksProvider>(
  builder: (context, provider, _) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Status, Priority and Project share one row with equal widths.
      const Row(
        children: [
          Expanded(child: StatusFilterMenu()),
          AppGap.w8,
          Expanded(child: PriorityFilterMenu()),
          AppGap.w8,
          Expanded(child: ProjectFilterMenu()),
        ],
      ),
      // Shown only after the user picks a filter, like the web.
      if (provider.hasActiveFilters)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: provider.clearFilters,
            child: const Text(AppStrings.clearAll, style: AppTextStyles.bodyMuted),
          ),
        ),
    ],
  ),
   ),
              AppGap.h16,
              Consumer<TasksProvider>(
                builder: (context, provider, _){
                  if (tasksLoading) return const TaskBoardSkeleton();
                  final error = provider.errorMessage;
                  if (error != null){
                    return AppErrorView(message: error, onRetry: _onRefresh);
                  }
                  // The web board's four columns, stacked for the phone.
                  // Every column is always shown; an empty one shows "—".
                  final columns = provider.tasksByStatus;
                  return Column(
                    children: [
                      for (final entry in columns.entries)
                        TaskStatusColumn(
                          status: entry.key,
                          tasks: entry.value,
                          onTapTask: (task) async {
                            final dashboard = context.read<DashboardProvider>();
                            await Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => TaskDetailPage(task: task)),
                            );
                            dashboard.loadSummary();
                            tasksProvider.loadTasks(silent: true);
                          },
                        ),
                    ],
                  );
                })
          ],
        ),
      ),
    ),
    );
  }


}