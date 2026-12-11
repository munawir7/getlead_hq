import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// Shown in release builds in place of a widget that failed to build
/// (instead of Flutter's grey box). It never shows the error itself.
class AppErrorFallback extends StatelessWidget {
  const AppErrorFallback({super.key});

  @override
  Widget build(BuildContext context) {
    // May be built outside MaterialApp, so it brings its own direction.
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.white,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.s16),
            child: Text(
              AppStrings.somethingWentWrong,
              textAlign: TextAlign.center,
              style: AppTextStyles.errorFallback,
            ),
          ),
        ),
      ),
    );
  }
}
