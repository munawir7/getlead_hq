import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';

enum StaffTab { dashboard, attendance, leave, profile }

extension StaffTabX on StaffTab {
  String get label => switch (this) {
        StaffTab.dashboard => AppStrings.dashboard,
        StaffTab.attendance => AppStrings.attendance,
        StaffTab.leave => AppStrings.leave,
        StaffTab.profile => AppStrings.profile,
      };

  IconData get icon => switch (this) {
        StaffTab.dashboard => Icons.grid_view_outlined,
        StaffTab.attendance => Icons.calendar_today_outlined,
        StaffTab.leave => Icons.description_outlined,
        StaffTab.profile => Icons.person_outline,
      };
}

/// Mobile version of the web side menu: a full-width segmented bar, so all
/// four sections stay visible even on small phones.
class StaffSectionTabs extends StatelessWidget {
  final StaffTab selected;
  final ValueChanged<StaffTab> onSelected;

  const StaffSectionTabs({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final tab in StaffTab.values)
            Expanded(
              child: _TabSegment(
                tab: tab,
                isSelected: tab == selected,
                onTap: () => onSelected(tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabSegment extends StatelessWidget {
  final StaffTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabSegment({required this.tab, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textMuted;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? AppColors.profileBand : AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius - 2),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.rowRadius - 2),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Icon(tab.icon, size: 20, color: color),
                AppGap.h4,
                Text(
                  tab.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.tileLabel.copyWith(
                    color: color,
                    letterSpacing: 0,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
