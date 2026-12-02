import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_history_entity.dart';

/// Task history, newest first. Only the latest [visibleCount] entries are
/// shown; a "View all history" toggle below them opens the rest.
class TaskHistorySection extends StatefulWidget {
  static const int visibleCount = 5;

  final List<TaskHistoryEntity> history;

  const TaskHistorySection({super.key, required this.history});

  @override
  State<TaskHistorySection> createState() => _TaskHistorySectionState();
}

class _TaskHistorySectionState extends State<TaskHistorySection> {
  bool _showAll = false;

  static String _actionText(String action) {
    switch (action) {
      case 'status_changed':
        return 'changed status';
      default:
        return action.replaceAll('_', ' ');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Newest first, whatever order the API sends.
    final history = [...widget.history]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final hasMore = history.length > TaskHistorySection.visibleCount;
    final visible = _showAll || !hasMore ? history : history.take(TaskHistorySection.visibleCount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.history, style: AppTextStyles.taskTitle),
        const SizedBox(height: 12),
        if (history.isEmpty)
          const Text(AppStrings.noHistoryYet, style: AppTextStyles.taskMeta)
        else
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final h in visible) _HistoryRow(entry: h, action: _actionText(h.action))],
            ),
          ),
        if (hasMore)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showAll = !_showAll),
              iconAlignment: IconAlignment.end,
              icon: Icon(_showAll ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded),
              label: Text(_showAll ? AppStrings.showLessHistory : AppStrings.viewAllHistory(history.length)),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final TaskHistoryEntity entry;
  final String action;

  const _HistoryRow({required this.entry, required this.action});

  @override
  Widget build(BuildContext context) {
    final newValue = entry.newValue;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${entry.staffName} $action', style: AppTextStyles.taskMeta),
                if (newValue != null) Text('→ $newValue', style: AppTextStyles.taskMeta),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(timeAgo(entry.createdAt), style: AppTextStyles.taskMeta),
        ],
      ),
    );
  }
}
