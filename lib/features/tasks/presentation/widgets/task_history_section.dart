import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_history_entity.dart';


 class TaskHistorySection extends StatelessWidget {
  final List<TaskHistoryEntity> history;

  const TaskHistorySection({super.key, required this.history});

  String _actionText(String action){
    switch (action) {
      case 'status_changed':
       return 'changed status';
     default:
     return action.replaceAll('_', ' ');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          const Text('History', style: AppTextStyles.taskTitle),
          const SizedBox(height: 12),
             if (history.isEmpty)
          const Text('No history yet', style: AppTextStyles.taskMeta)
             else
          ...history.map(
          (h) => Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ) ,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${h.staffName} ${_actionText(h.action)}',
                      style: AppTextStyles.taskMeta,
                    ),
                    if (h.newValue != null)
                    Text(
                      '→ ${h.newValue}',
                      style: AppTextStyles.taskMeta,
                    )
                  ]
                )),
                Text(timeAgo(h.createdAt), style: AppTextStyles.taskMeta),
              ]
            )
            )
          )
      ]
    );
     
  }
 }