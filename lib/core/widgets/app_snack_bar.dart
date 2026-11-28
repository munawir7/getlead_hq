import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Green success / red error snackbar used across the app.
abstract final class AppSnackBar {
  static void show(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? AppColors.overdueBg : AppColors.completedBg,
          content: Text(
            message,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isError ? AppColors.overdueText : AppColors.completedText,
            ),
          ),
        ),
      );
  }
}
