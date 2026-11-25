
import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

class TaskCard extends StatelessWidget{
  final TaskEntity task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  

  @override  
  Widget build(BuildContext context){ 
  final badge = _badgeStyle(task.status);

  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: AppTextStyles.taskTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )),
                SizedBox(width: 8,),
                _StatusBadge(
                  label: badge.$1,
                  background: badge.$2,
                  border: badge.$3,
                  textColor: badge.$4,
    
                )
            ],
          ),
          if (task.description != null && task.description!.isNotEmpty) ...[
            SizedBox(height: 6),
            Text(
              task.description!,
              style: AppTextStyles.taskMeta,
              
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
         ],
         const SizedBox(height: 12,),
         Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _MetaItem(icon: Icons.person_outline, text: task.assigneeName),
            _MetaItem(icon: Icons.folder_outlined, text: task.category),
            if (task.dueDate != null)
            _MetaItem(
              icon: Icons.calendar_today_outlined,
              text: _formatDate(task.dueDate!),
            ),
          ],
         )
        ],
      ),
    ),
  );
  }
  (String, Color, Color, Color) _badgeStyle(TaskStatus status){
    switch (status) {
      case TaskStatus.pending:
       return ('Pending', AppColors.dueTodayBg, AppColors.dueTodayBorder,
       AppColors.dueTodayText );
      case TaskStatus.inProgress:
       return('In Progress', AppColors.inProgressBg, AppColors.inProgressBorder, AppColors.inProgressText);

      case TaskStatus.blocked:
       return('Blocked', AppColors.overdueBg, AppColors.overdueBorder, 
       AppColors.overdueText );
      case TaskStatus.done:
       return ('Done', AppColors.completedBg, AppColors.completedBorder, AppColors.completedText);
    }

  }  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
  class _StatusBadge extends StatelessWidget{
    final String label;
    final Color background;
    final Color border;
    final Color textColor;

    const _StatusBadge({
      required this.label,
      required this.background,
      required this.border,
      required this.textColor
    });

    @override
    Widget build(BuildContext context) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10, vertical: 4
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      );
    }
  }

  class _MetaItem extends StatelessWidget{
    final IconData icon;
    final String text;

    const _MetaItem({required this.icon, required this.text});

    @override
    Widget build(BuildContext context){
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted,),
          SizedBox(width: 4,),
          Text(text, style: AppTextStyles.taskMeta,)
        ],
      );
    }
  }
