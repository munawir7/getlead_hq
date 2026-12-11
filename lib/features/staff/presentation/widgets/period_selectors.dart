import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// ‹  November 2026  ›   (a null callback disables that arrow)
class MonthNavigator extends StatelessWidget {
  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const MonthNavigator({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _NavButton(
          icon: Icons.chevron_left,
          tooltip: AppStrings.previousMonth,
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(label, textAlign: TextAlign.center, style: AppTextStyles.sectionTitle),
        ),
        _NavButton(icon: Icons.chevron_right, tooltip: AppStrings.nextMonth, onPressed: onNext),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _NavButton({required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rowRadius)),
      ),
    );
  }
}

/// Compact bordered year dropdown ("2026 ⌄").
class YearSelector extends StatelessWidget {
  final int year;
  final List<int> years;
  final ValueChanged<int>? onChanged;

  const YearSelector({super.key, required this.year, required this.years, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: year,
          isDense: true,
          borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          dropdownColor: AppColors.white,
          style: AppTextStyles.rowTitle.copyWith(fontWeight: FontWeight.w700),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.dark),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
          items: [for (final y in years) DropdownMenuItem(value: y, child: Text('$y'))],
          onChanged: onChanged == null ? null : (y) => y == null ? null : onChanged!(y),
        ),
      ),
    );
  }
}
