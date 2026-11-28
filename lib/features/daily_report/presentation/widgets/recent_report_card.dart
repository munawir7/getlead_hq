import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_helper.dart';

/// One row in "Recent Reports": date on the left, time and Edit on the right.
class RecentReportCard extends StatelessWidget {
  final DateTime date;
  final String time;
  final VoidCallback? onEdit;

  const RecentReportCard({
    super.key,
    required this.date,
    required this.time,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final formattedTime = formatReportTime(time);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            // Date and time stack on the left so the row still fits with a
            // large system font; "Edit" always stays visible on the right.
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formatShortDate(date), style: AppTextStyles.rowTitle),
                      if (formattedTime.isNotEmpty) ...[
                        AppGap.h4,
                        Text(formattedTime, style: AppTextStyles.bodyMuted),
                      ],
                    ],
                  ),
                ),
                AppGap.w8,
                const Text(AppStrings.edit, style: AppTextStyles.linkAction),
                const SizedBox(width: 4),
                const Text('✏️', style: TextStyle(fontSize: AppSizes.emojiSmall)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
