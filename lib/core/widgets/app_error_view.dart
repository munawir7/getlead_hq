import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// Inline error message with a Retry button.
class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AppErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s32),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: AppSizes.iconChip),
          AppGap.h12,
          Text(message, textAlign: TextAlign.center, style: AppTextStyles.bodyMuted),
          AppGap.h8,
          TextButton(
            onPressed: onRetry,
            child: const Text(AppStrings.retry, style: AppTextStyles.linkAction),
          ),
        ],
      ),
    );
  }
}
