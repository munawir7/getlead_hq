import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_comment_entity.dart';

   class TaskCommentSection extends StatelessWidget {
    final List<TaskCommentEntity> comments;

    const TaskCommentSection({super.key, required this.comments});

    @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Comments (${comments.length})', style: AppTextStyles.taskTitle,),
        const SizedBox(height: 12,),
        if (comments.isEmpty)
           const Text('No comments yet', style: AppTextStyles.taskMeta,)
           else 
           ...comments.map(
            (c) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.mutedSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(
                        c.staffName,
                        style: AppTextStyles.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,

                      )),
                      Text(timeAgo(c.createdAt), style: AppTextStyles.taskMeta
                      ,),
                    ],
                  ),
                  const SizedBox(height: 4,),
                  Text(c.comment, style: AppTextStyles.taskMeta,)
                ],
              ),
            )
           )
      ],
    );
  }
   }