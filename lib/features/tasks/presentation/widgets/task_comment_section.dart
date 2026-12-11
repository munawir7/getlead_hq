import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/core/widgets/app_initials_avatar.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_comment_entity.dart';

/// The task's comments, oldest first, or "No comments yet".
/// The section title ("Comments (3)") is shown by the page.
class TaskCommentSection extends StatelessWidget {
  final List<TaskCommentEntity> comments;

  const TaskCommentSection({super.key, required this.comments});

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return const Text(AppStrings.noCommentsYet, style: AppTextStyles.taskMeta);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final comment in comments) _CommentCard(comment: comment)],
    );
  }
}

/// (SM) Sample Manager · 2h ago
///      Please add the new pricing.
class _CommentCard extends StatelessWidget {
  static const double _avatarRadius = AppSizes.avatarRadiusSm;

  final TaskCommentEntity comment;

  const _CommentCard({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s8),
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.mutedSurface,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppInitialsAvatar(
            initials: getWordInitials(comment.staffName),
            radius: _avatarRadius,
            fontSize: AppSizes.avatarFontSm,
            backgroundColor: AppColors.avatarMutedBg,
            textColor: AppColors.avatarMutedText,
          ),
          AppGap.w10,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        comment.staffName,
                        style: AppTextStyles.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppGap.w8,
                    Text(timeAgo(comment.createdAt), style: AppTextStyles.taskMeta),
                  ],
                ),
                AppGap.h4,
                Text(comment.comment, style: AppTextStyles.readable),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
