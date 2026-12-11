import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';

import 'package:getlead_hq/core/theme/app_text_styles.dart';

class AppBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color border;
  final Color textColor;
  final IconData? icon;

  /// Shows a small dot before the label ("● High"), like the web pills.
  final bool showDot;

  const AppBadge({
    super.key,
    required this.label,
    required this.background,
    required this.border,
    required this.textColor,
    this.icon,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10, vertical: AppSpacing.s5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: AppSizes.badgeDot,
              height: AppSizes.badgeDot,
              decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
            ),
            AppGap.w6,
          ],
          if (icon != null) ...[Icon(icon, size: AppSizes.iconXs, color: textColor), AppGap.w4],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.badge.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
