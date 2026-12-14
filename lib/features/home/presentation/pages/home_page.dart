import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/navigation/navigation.dart';
import 'package:getlead_hq/core/widgets/app_top_bar.dart';
import 'package:getlead_hq/features/assets/presentation/pages/assets_page.dart';
import 'package:getlead_hq/features/auth/presentation/confirm_logout.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_page.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/report_reminder_button.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/home/presentation/widgets/help_support_sheet.dart';
import 'package:getlead_hq/features/home/presentation/widgets/home_drawer.dart';
import 'package:getlead_hq/features/push/presentation/push_controller.dart';
import 'package:getlead_hq/features/reminders/presentation/report_reminder_controller.dart';
import 'package:getlead_hq/features/staff/presentation/pages/staff_page.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/my_tasks_page.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const List<Widget> _tabs = [MyTasksPage(), DailyReportPage(), AssetsPage(), StaffPage()];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final home = context.read<HomeProvider>();
    final reminder = ReportReminderController.maybeOf(context);
    final push = PushController.maybeOf(context);
    await home.start();
    // Opened by tapping "Daily report pending": go straight to Daily Report.
    if (await reminder?.openedFromReminder() ?? false) {
      home.changeTab(HomeProvider.dailyReportTab);
    }
    reminder?.sync();
    push?.start();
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

  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openMenu() => _scaffoldKey.currentState?.openDrawer();

  /// Menu actions close the menu first, then run with this page's context.
  void _openDoneTasks() {
    _scaffoldKey.currentState?.closeDrawer();
    AppNavigation.openTaskList(context, TaskStatus.done);
  }

  void _openProfile() {
    _scaffoldKey.currentState?.closeDrawer();
    AppNavigation.openProfile(context);
  }

  void _openHelp() {
    _scaffoldKey.currentState?.closeDrawer();
    HelpSupportSheet.show(context);
  }

  void _logout() {
    _scaffoldKey.currentState?.closeDrawer();
    confirmLogout(context);
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final currentIndex = home.currentIndex;

    return Scaffold(
      key: _scaffoldKey,
      drawer: HomeDrawer(
        onDoneTasks: _openDoneTasks,
        onProfile: _openProfile,
        onHelp: _openHelp,
        onLogout: _logout,
      ),
      appBar: AppTopBar(
        name: home.staffName,
        onMenuTap: _openMenu,
        onAvatarTap: _openMenu,
        actions: const [ReportReminderButton()],
      ),
      body: SafeArea(child: _tabs[currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        onTap: context.read<HomeProvider>().changeTab,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.check_box_outlined), label: AppStrings.myTasks),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            label: AppStrings.dailyReport,
          ),
          BottomNavigationBarItem(icon: Icon(Icons.work_outline), label: AppStrings.assets),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: AppStrings.staffTab),
        ],
      ),
    );
  }
}
