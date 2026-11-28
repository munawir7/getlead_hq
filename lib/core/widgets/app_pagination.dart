import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/app_text_styles.dart';

/// Numbered page buttons like the web ("1 2 3 4", current page in red).
/// Hidden when there is only one page.
class AppPagination extends StatelessWidget {
  static const double _buttonSize = 44;

  final int page;
  final int pageCount;
  final ValueChanged<int> onPageSelected;

  const AppPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (pageCount <= 1) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppGap.gridSpacing / 1.5,
      runSpacing: AppGap.gridSpacing / 1.5,
      children: [
        for (var p = 1; p <= pageCount; p++)
          _PageButton(
            number: p,
            isCurrent: p == page,
            size: _buttonSize,
            onTap: () => onPageSelected(p),
          ),
      ],
    );
  }
}

class _PageButton extends StatelessWidget {
  final int number;
  final bool isCurrent;
  final double size;
  final VoidCallback onTap;

  const _PageButton({
    required this.number,
    required this.isCurrent,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.rowRadius - 4);
    return Semantics(
      button: true,
      selected: isCurrent,
      label: 'Page $number',
      child: Material(
        color: isCurrent ? AppColors.primary : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: isCurrent ? AppColors.primary : AppColors.border),
        ),
        child: InkWell(
          onTap: isCurrent ? null : onTap,
          borderRadius: radius,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Text(
                '$number',
                style: AppTextStyles.rowTitle.copyWith(
                  color: isCurrent ? AppColors.white : AppColors.dark,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
