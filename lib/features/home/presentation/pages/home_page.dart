import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/session/app_session.dart';
import 'package:getlead_hq/core/widgets/app_dialog.dart';
import 'package:getlead_hq/core/widgets/app_top_bar.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_page.dart';
import 'package:getlead_hq/features/assets/presentation/pages/assets_page.dart';
import 'package:getlead_hq/features/staff/presentation/pages/staff_page.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/my_tasks_page.dart';
import '../../../reminders/presentation/report_reminder_controller.dart';
import '../providers/home_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const List<Widget> _tabs = [
    MyTasksPage(),
    DailyReportPage(),
    AssetsPage(),
    StaffPage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final home = context.read<HomeProvider>();
    final reminder = ReportReminderController.maybeOf(context);
    await home.start();
    // Opened by tapping "Daily report pending": go straight to Daily Report.
    if (await reminder?.openedFromReminder() ?? false) {
      home.changeTab(HomeProvider.dailyReportTab);
    }
    reminder?.sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back in the app (maybe checked in or reported on the web meanwhile):
  /// check the reminder again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ReportReminderController.maybeOf(context)?.sync();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await AppDialog.show(
      context,
      title: AppStrings.logout,
      message: AppStrings.logoutConfirm,
      confirmText: AppStrings.logout,
      cancelText: AppStrings.cancel,
    );
    if (confirmed != true || !mounted) return;

    await context.read<LoginProvider>().logout();
    // Throws away every provider holding this user's data.
    AppSession.end();
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final currentIndex = home.currentIndex;

    return Scaffold(
      appBar: AppTopBar(name: home.staffName, onAvatarTap: _confirmLogout),
      body: SafeArea(child: _tabs[currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        onTap: context.read<HomeProvider>().changeTab,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box_outlined),
            label: 'My Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            label: 'Daily Report',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            label: 'Assets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Staff',
          ),
        ],
      ),
    );
  }
}
