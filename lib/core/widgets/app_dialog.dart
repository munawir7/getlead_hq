import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// The app's confirm / message dialog. Returns true when the confirm
/// button is tapped, false for cancel, null when dismissed.
class AppDialog {
  AppDialog._();

  /// [isDestructive]: the confirm button uses the error colour (Log out,
  /// Discard), for actions that lose something.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = AppStrings.ok,
    String? cancelText,
    bool barrierDismissible = true,
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          surfaceTintColor: Colors.transparent,
          title: Text(title, style: AppTextStyles.dialogTitle),
          content: Text(message, style: AppTextStyles.dialogBody),
          actions: [
            if (cancelText != null)
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
                child: Text(cancelText),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: isDestructive ? AppColors.error : AppColors.primary,
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              child: Text(confirmText),
            ),
          ],
        );
      },
    );
  }
}
