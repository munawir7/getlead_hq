import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// White section of the task details page, with an optional title
/// ("Details", "Comments (2)"...) above its content.
class TaskSectionCard extends StatelessWidget {
  static const double _padding = AppSpacing.s16;

  final String? title;
  final Widget child;

  const TaskSectionCard({super.key, this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[Text(title, style: AppTextStyles.sectionTitle), AppGap.h8],
          child,
        ],
      ),
    );
  }
}
