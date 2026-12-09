import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/session/app_session.dart';
import 'package:getlead_hq/core/widgets/app_dialog.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:provider/provider.dart';

/// Asks "Are you sure you want to log out?" and, if confirmed, logs out
/// and ends the session (back to the login page). Used by the top-bar
/// avatar and the Log out button on the Profile.
Future<void> confirmLogout(BuildContext context) async {
  final confirmed = await AppDialog.show(
    context,
    title: AppStrings.logout,
    message: AppStrings.logoutConfirm,
    confirmText: AppStrings.logout,
    cancelText: AppStrings.cancel,
    isDestructive: true,
  );
  if (confirmed != true || !context.mounted) return;

  await context.read<LoginProvider>().logout();
  // Throws away every provider holding this user's data.
  AppSession.end();
}
