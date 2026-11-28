import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/app_text_styles.dart';

/// Compact bordered dropdown for list filters. The first entry is the
/// "All …" option, which maps to null.
class AppFilterDropdown<T> extends StatelessWidget {
  final String allLabel;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  const AppFilterDropdown({
    super.key,
    required this.allLabel,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = value != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isActive ? AppColors.profileBand : AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T?>(
          value: value,
          isDense: true,
          isExpanded: true,
          padding: const EdgeInsets.symmetric(vertical: 10),
          borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          dropdownColor: AppColors.white,
          icon: Icon(Icons.keyboard_arrow_down, color: isActive ? AppColors.primary : AppColors.dark),
          style: AppTextStyles.rowTitle.copyWith(color: isActive ? AppColors.primary : AppColors.dark),
          items: [
            DropdownMenuItem<T?>(value: null, child: Text(allLabel, overflow: TextOverflow.ellipsis)),
            for (final entry in options.entries)
              DropdownMenuItem<T?>(
                value: entry.key,
                child: Text(entry.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
