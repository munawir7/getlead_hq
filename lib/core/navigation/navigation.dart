import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/security/secure_screen.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:getlead_hq/features/auth/presentation/pages/splash_page.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_form_page.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_view_page.dart';
import 'package:getlead_hq/features/home/presentation/pages/home_page.dart';
import 'package:getlead_hq/features/staff/presentation/pages/apply_leave_page.dart';
import 'package:getlead_hq/features/staff/presentation/pages/profile_page.dart';
import 'package:getlead_hq/features/staff/presentation/providers/leave_provider.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/add_task_page.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/task_detail_page.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/task_list_page.dart';
import 'package:provider/provider.dart';

/// All of the app's navigation in one place:
///
/// * [AppRoutes]: the named routes (splash, login, home) and their pages.
/// * [AppNavigator]: the global navigator, for places with no
///   BuildContext (the session-expired logout).
/// * [AppNavigation]: one method per screen. Screens call these instead of
///   building routes themselves, so every page is opened the same way and
///   can be found here.
///
/// Closing the current screen or a dialog (`Navigator.pop`) stays where it
/// happens, as do dialogs and bottom sheets (they are popups, not screens).

/// The named routes.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';

  /// The page for each named route (MaterialApp.routes).
  static final Map<String, WidgetBuilder> pages = {
    splash: (_) => const SplashPage(),
    // No screenshots while the PIN is typed.
    login: (_) => const SecureScreen(child: LoginPage()),
    home: (_) => const HomePage(),
  };
}

/// Global navigation access for places without a BuildContext
/// (for example the Dio interceptor when the session expires).
abstract final class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Clears the whole navigation stack and opens the login page.
  static void resetToLogin({String? message}) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);

    if (message != null) {
      messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)));
    }
  }
}

/// Opens each screen of the app.
abstract final class AppNavigation {
  static Future<T?> _push<T>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

  // ---- Start ----

  /// Replaces the current screen with Home (after login or the splash).
  static void goHome(BuildContext context) =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);

  /// Replaces the current screen with the login page (splash, no session).
  static void goLogin(BuildContext context) =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);

  // ---- Tasks ----

  /// Create task. The list reloads by itself after a task is created.
  static Future<void> openAddTask(BuildContext context) => _push(context, const AddTaskPage());

  /// One status's tasks (Pending, In progress, Blocked, Done).
  static Future<void> openTaskList(BuildContext context, TaskStatus status) =>
      _push(context, TaskListPage(status: status));

  /// Task details (status, priority, comments, history).
  static Future<void> openTaskDetail(BuildContext context, TaskEntity task) =>
      _push(context, TaskDetailPage(task: task));

  // ---- Daily report ----

  /// A submitted report, read-only.
  static Future<void> openDailyReport(
    BuildContext context, {
    required DailyReportEntity report,
    required String role,
  }) => _push(context, DailyReportViewPage(report: report, role: role));

  /// The report form for [date]. True when the report was submitted.
  static Future<bool> openDailyReportForm(
    BuildContext context, {
    required DateTime date,
    required String role,
  }) async {
    final submitted = await _push<bool>(context, DailyReportFormPage(date: date, role: role));
    return submitted == true;
  }

  // ---- Assets ----

  /// Asset details (the web "eye" action).
  static Future<void> openAssetDetail(BuildContext context, int assetId) =>
      _push(context, AssetDetailPage(assetId: assetId));

  // ---- Staff ----

  /// Apply for Leave, from anywhere (Leave tab, Dashboard quick action).
  /// Makes sure leave balances are loaded first, and shows the result.
  /// True when a request was submitted.
  /// My profile (from the side menu).
  static Future<void> openProfile(BuildContext context) => _push(context, const ProfilePage());

  static Future<bool> openApplyLeave(BuildContext context) async {
    final leave = context.read<LeaveProvider>();
    if (leave.balances.isEmpty) {
      await leave.load();
      if (!context.mounted) return false;
      if (leave.balances.isEmpty) {
        AppSnackBar.show(context, leave.error ?? AppStrings.unknowError, isError: true);
        return false;
      }
    }

    final submitted = await _push<bool>(context, const ApplyLeavePage());
    if (submitted == true && context.mounted) {
      AppSnackBar.show(context, AppStrings.leaveApplied);
      return true;
    }
    return false;
  }
}
