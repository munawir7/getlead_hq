import 'package:flutter/material.dart';

class AppDialog {
  AppDialog._();

  static Future<bool?> show(
    BuildContext context, {
      required String title,
      required String message,
      String confirmText = 'OK',
      String? cancelText,
      bool barrierDismissible = true,
    }
  ) {
    return showDialog<bool>(
      context: context, 
      barrierDismissible: barrierDismissible,
      builder: (dialogContext){
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            if (cancelText != null)
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(cancelText),
              ),
              TextButton(onPressed: ()=> Navigator.of(dialogContext).pop(true), 
              child: Text(confirmText))
          ],
        );
      });
  }
}