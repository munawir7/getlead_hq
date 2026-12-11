import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';

/// One row in "Recent Reports": date and time on the left, "View" on the
/// right. Reports are read-only on mobile.
class RecentReportCard extends StatelessWidget {
  final DateTime date;
  final String time;
  final VoidCallback? onView;

  const RecentReportCard({super.key, required this.date, required this.time, this.onView});

  @override
  Widget build(BuildContext context) {
    final formattedTime = formatReportTime(time);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s10),
      child: Material(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        child: InkWell(
          onTap: onView,
          borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s16,
            ),
            // Date and time stack on the left so the row still fits with a
            // large system font; "View" always stays visible on the right.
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
                const Icon(
                  Icons.visibility_outlined,
                  size: AppSizes.iconMd,
                  color: AppColors.primary,
                ),
                AppGap.w4,
                const Text(AppStrings.view, style: AppTextStyles.linkAction),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
