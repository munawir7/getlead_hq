import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// Compact filter chip: icon, label, selected-count badge and arrow.
///
/// Fills the width it is given (three chips share one row on My Tasks).
/// The label shrinks with "…" only when space is really short.
class TaskFilterChip extends StatelessWidget {
  static const double _iconSize = 16;

  final String label;
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  const TaskFilterChip({
    super.key,
    required this.label,
    required this.icon,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = count > 0;
    final Color color = isActive ? AppColors.primary : AppColors.textMuted;
    final radius = BorderRadius.circular(20);

    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        // At least 44 px tall: a comfortable tap target.
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withValues(alpha: 0.08) : AppColors.white,
          border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
          borderRadius: radius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: _iconSize, color: color),
            AppGap.w4,
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMuted.copyWith(color: color),
              ),
            ),
            if (isActive) ...[
              AppGap.w4,
              CircleAvatar(
                radius: 8,
                backgroundColor: AppColors.primary,
                child: Text(
                  '$count',
                  style: AppTextStyles.badge.copyWith(color: AppColors.white, fontSize: 10),
                ),
              ),
            ],
            AppGap.w2,
            Icon(Icons.keyboard_arrow_down, size: _iconSize, color: color),
          ],
        ),
      ),
    );
  }
}
