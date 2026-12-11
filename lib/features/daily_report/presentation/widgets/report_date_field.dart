import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/theme/app_theme.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';

/// Read-only date field that opens a date picker on tap.
class ReportDateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const ReportDateField({super.key, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.fieldFill,
      shape: const RoundedRectangleBorder(
        borderRadius: AppTheme.radius,
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const RoundedRectangleBorder(borderRadius: AppTheme.radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s16),
          child: Row(
            children: [
              Expanded(child: Text(formatDisplayDate(date), style: AppTextStyles.input)),
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.textMuted,
                size: AppSizes.iconSize,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
