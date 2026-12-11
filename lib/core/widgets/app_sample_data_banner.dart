import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// Yellow notice shown while a section runs on sample data.
class AppSampleDataBanner extends StatelessWidget {
  final String message;

  const AppSampleDataBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: AppSizes.iconMd, color: AppColors.warningText),
          AppGap.w8,
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMuted.copyWith(color: AppColors.warningText),
            ),
          ),
        ],
      ),
    );
  }
}
