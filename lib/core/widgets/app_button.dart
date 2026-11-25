import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'app_loader.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? trailingIcon;
  final Color? backgroundColor;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.trailingIcon,
    this.backgroundColor,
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
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: ElevatedButton(
        style: backgroundColor == null
        ? _style
        : _style.copyWith(
        backgroundColor: WidgetStatePropertyAll(backgroundColor),
      ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
        ? const AppLoader(size: 22, color: AppColors.white,)
        : Row(
mainAxisSize: MainAxisSize.min,
children: [
  Text(label, style: AppTextStyles.button,),
  if (trailingIcon != null) ...[
    AppGap.w8,
    Icon(trailingIcon, size: 20),
  ]
],
        )
        ),
    );
  }

}