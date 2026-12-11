import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/theme/app_theme.dart';
import 'package:getlead_hq/core/widgets/app_loader.dart';

/// Primary filled button.
///
/// Full width by default. Use `expanded: false` for a compact button that
/// sits in a row (for example Back / Next).
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? trailingIcon;
  final Color? backgroundColor;
  final bool expanded;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.trailingIcon,
    this.backgroundColor,
    this.expanded = true,
  });

  static final ButtonStyle _style = ElevatedButton.styleFrom(
    backgroundColor: AppColors.dark,
    foregroundColor: AppColors.white,
    disabledBackgroundColor: AppColors.darkDisabled,
    disabledForegroundColor: AppColors.white,
    elevation: 0,
    shape: const RoundedRectangleBorder(borderRadius: AppTheme.radius),
  );

  @override
  Widget build(BuildContext context) {
    final color = backgroundColor;
    return SizedBox(
      width: expanded ? double.infinity : null,
      height: expanded ? AppSizes.buttonHeight : AppSizes.compactButtonHeight,
      child: ElevatedButton(
        style: _style.copyWith(
          backgroundColor: color == null ? null : WidgetStatePropertyAll(color),
          padding: expanded
              ? null
              : const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AppSpacing.s24)),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const AppLoader(size: AppSizes.iconSize, color: AppColors.white)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: expanded ? AppTextStyles.button : AppTextStyles.buttonCompact,
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    AppGap.w8,
                    Icon(trailingIcon, size: AppSizes.iconLg),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Secondary white button with a border, for actions like "Back".
class AppSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;

  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.compactButtonHeight,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.dark,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          shape: const RoundedRectangleBorder(borderRadius: AppTheme.radius),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[Icon(leadingIcon, size: AppSizes.iconMd), AppGap.w8],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.buttonCompact,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
