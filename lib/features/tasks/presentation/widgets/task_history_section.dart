import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_history_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/task_labels.dart';

/// Task history, newest first, as plain sentences
/// ("**Sample Manager** changed status to Done").
///
/// Only the latest [visibleCount] entries are shown; a "View all history"
/// toggle below them opens the rest. The "History" title is shown by the page.
class TaskHistorySection extends StatefulWidget {
  static const int visibleCount = 5;

  final List<TaskHistoryEntity> history;

  const TaskHistorySection({super.key, required this.history});

  /// What the person did, written for a reader: raw API values are turned
  /// into the names used everywhere else in the app.
  static String describe(TaskHistoryEntity entry) {
    final value = entry.newValue;
    switch (entry.action) {
      case 'status_changed':
        return AppStrings.historyStatus(TaskLabels.status(TaskStatus.fromApi(value)));
      case 'priority_changed':
        return AppStrings.historyPriority(TaskLabels.priority(value ?? ''));
      case 'created':
        return AppStrings.historyCreated;
      case 'commented':
      case 'comment_added':
        return AppStrings.historyCommented;
      default:
        final action = entry.action.replaceAll('_', ' ');
        return value == null || value.isEmpty ? action : '$action: $value';
    }
  }

  @override
  State<TaskHistorySection> createState() => _TaskHistorySectionState();
}

class _TaskHistorySectionState extends State<TaskHistorySection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    // Newest first, whatever order the API sends.
    final history = [...widget.history]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (history.isEmpty) {
      return const Text(AppStrings.noHistoryYet, style: AppTextStyles.taskMeta);
    }
    final hasMore = history.length > TaskHistorySection.visibleCount;
    final visible = _showAll || !hasMore ? history : history.take(TaskHistorySection.visibleCount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final h in visible) _HistoryRow(entry: h)],
          ),
        ),
        if (hasMore)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showAll = !_showAll),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _showAll ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
              ),
              label: Text(
                _showAll ? AppStrings.showLessHistory : AppStrings.viewAllHistory(history.length),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              ),
            ),
          ),
      ],
    );
  }
}

/// ● **Sample Manager** changed status to Done        2h ago
class _HistoryRow extends StatelessWidget {
  static const double _dotSize = 8;

  final TaskHistoryEntity entry;

  const _HistoryRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s6),
            child: Container(
              width: _dotSize,
              height: _dotSize,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            ),
          ),
          AppGap.w10,
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: entry.staffName, style: AppTextStyles.bodyStrong),
                  TextSpan(text: ' ${TaskHistorySection.describe(entry)}'),
                ],
              ),
              style: AppTextStyles.readable,
            ),
          ),
          AppGap.w8,
          Text(timeAgo(entry.createdAt), style: AppTextStyles.taskMeta),
        ],
      ),
    );
  }
}
