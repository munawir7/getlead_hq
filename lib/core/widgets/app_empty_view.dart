import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/app_text_styles.dart';

/// Friendly empty state: muted icon with a short message.
class AppEmptyView extends StatelessWidget {
  final IconData icon;
  final String message;

  const AppEmptyView({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: AppSizes.iconChip, color: AppColors.border),
            AppGap.h12,
            Text(message, textAlign: TextAlign.center, style: AppTextStyles.bodyMuted),
          ],
        ),
      ),
    );
  }
}
