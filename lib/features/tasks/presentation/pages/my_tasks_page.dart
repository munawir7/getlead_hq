import 'package:flutter/material.dart';
import 'package:getlead_hq/core/widgets/app_loader.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/task_detail_page.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_card.dart';

import '../widgets/task_summary_card.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:provider/provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/dashboard_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/add_task_page.dart';
import '../widgets/task_status_tabs.dart';
import 'package:getlead_hq/core/widgets/app_search_field.dart';
import '../widgets/priority_filter_menu.dart';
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
    final summary = context.watch<DashboardProvider>().summary;
    final tasksProvider = context.watch<TasksProvider>();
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
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('My Tasks',
                style: AppTextStyles.pageTitle,
                ),
               AppGap.w8,
                Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 4),
                  child: Text('${tasksProvider.tasks.length} tasks', style: AppTextStyles.pageCount),
        
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _openAddTask,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add task'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                         ),
                         ),
                         ),
              ],
            ),
           AppGap.h16,
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSizes.gridSpacing,
              crossAxisSpacing:  AppSizes.gridSpacing,
              childAspectRatio: AppSizes.cardAspectRatio,
              children: [
                TaskSummaryCard(
                  label: 'OVERDUE', 
                  count: summary?.tasksOverdue ?? 0,
                  caption: 'Past due', 
                  backgroundColor: AppColors.overdueBg, 
                  borderColor: AppColors.overdueBorder, 
                  textColor: AppColors.overdueText
                  ),
                  TaskSummaryCard(
                    label: 'DUE TODAY', 
                    count: tasksProvider.dueTodayCount, 
                    caption: 'Due today', 
                    backgroundColor: AppColors.dueTodayBg, 
                    borderColor: AppColors.dueTodayBorder, 
                    textColor: AppColors.dueTodayText),
                  TaskSummaryCard(
                    label: 'IN PROGRESS',
                    count: tasksProvider.inProgressCount,
                    caption: 'Being worked',
                    backgroundColor: AppColors.inProgressBg,
                    borderColor: AppColors.inProgressBorder,
                    textColor: AppColors.inProgressText,
                  ),
                  TaskSummaryCard(
                    label: 'COMPLETED',
                    count: summary?.tasksCompletedWeek?? 0,
                    caption: 'Marked done',
                    backgroundColor: AppColors.completedBg,
                    borderColor: AppColors.completedBorder,
                    textColor: AppColors.completedText,
                  ),
              ],
              ),
              AppGap.h16,
              AppSearchField(
                hintText: 'Search tasks...',
                 onChanged: tasksProvider.search),
              AppGap.h16,
              Consumer<TasksProvider>(
  builder: (context, provider, _) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const StatusFilterMenu(),
      const PriorityFilterMenu(),
      if (provider.hasActiveFilters)
        TextButton(
          onPressed: provider.clearFilters,
          child: const Text('Clear all'),
        ),
      ],
    ),
   ),
              AppGap.h16,
              Consumer<TasksProvider>(
                builder: (context, provider, _) => TaskStatusTabs(
                  selectedStatus: provider.selectedStatus,
                  counts: provider.statusCounts,
                  onChanged: provider.changeStatus)),
              AppGap.h16,
              Consumer<TasksProvider>(
                builder: (context, provider, _){
                  if (provider.isLoading){
                    return const AppLoader();
                  }
                  if (provider.errorMessage != null){
                    return Text(provider.errorMessage!);
                  }
                  if (provider.tasks.isEmpty){
                    return Text(provider.emptyMessage);
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: provider.tasks.length,
                    itemBuilder: (context, index){
                      final task = provider.tasks[index];
                      return TaskCard(
                        task: task,
                        onTap: () async {
                          final dashboard = context.read<DashboardProvider>();
                          await Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => TaskDetailPage(task: task)),
                             );
                          dashboard.loadSummary();
                          tasksProvider.loadTasks(silent: true);
                           },
                        );
                    });
                })
          ],
        ),
      ),
    ),
    );
  }


}