import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

abstract final class AppTheme {
  static const BorderRadius radius = BorderRadius.all(Radius.circular(AppSizes.radius));

  static const OutlineInputBorder _border = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: AppColors.border),
  );
  static const OutlineInputBorder _focusedBorder = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: AppColors.primary, width: 1.5),
  );
  static const OutlineInputBorder _errorBorder = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: AppColors.error),
  );

  static InputDecoration inputDecoration({required String hint, IconData? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.hint,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.fieldFill,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: _border,
      enabledBorder: _border,
      focusedBorder: _focusedBorder,
      focusedErrorBorder: _errorBorder,
      errorStyle: AppTextStyles.error,
    );
  }

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    scaffoldBackgroundColor: AppColors.background,
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.primary),
  );
}
