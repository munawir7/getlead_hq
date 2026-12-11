import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/theme/app_theme.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';

/// Labelled, read-only date field that opens a picker on tap.
/// Matches the look of AppTextField (caps label, filled box).
class AppDateField extends StatelessWidget {
  final String label;
  final String hint;
  final DateTime? date;
  final VoidCallback? onTap;
  final String? errorText;

  const AppDateField({
    super.key,
    required this.label,
    required this.hint,
    required this.date,
    required this.onTap,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final value = date;
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.label),
        AppGap.h8,
        Material(
          color: AppColors.fieldFill,
          shape: RoundedRectangleBorder(
            borderRadius: AppTheme.radius,
            side: BorderSide(color: hasError ? AppColors.error : AppColors.border),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const RoundedRectangleBorder(borderRadius: AppTheme.radius),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value == null ? hint : formatDisplayDate(value),
                      style: value == null ? AppTextStyles.hint : AppTextStyles.input,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: AppColors.textMuted,
                    size: AppSizes.iconSize,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...[
          AppGap.h6,
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.s12),
            child: Text(errorText!, style: AppTextStyles.error.copyWith(color: AppColors.error)),
          ),
        ],
      ],
    );
  }
}
