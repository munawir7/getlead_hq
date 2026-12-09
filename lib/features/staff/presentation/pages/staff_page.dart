import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_config.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_sample_data_banner.dart';
import 'package:getlead_hq/features/home/presentation/home_tab_reselect.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/attendance_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/leave_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_dashboard_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_profile_provider.dart';
import 'package:getlead_hq/features/staff/presentation/views/attendance_view.dart';
import 'package:getlead_hq/features/staff/presentation/views/dashboard_view.dart';
import 'package:getlead_hq/features/staff/presentation/views/leave_view.dart';
import 'package:getlead_hq/features/staff/presentation/views/profile_view.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_section_tabs.dart';
import 'package:provider/provider.dart';

/// HR Staff Section: Dashboard, Attendance, Leave and Profile.
class StaffPage extends StatefulWidget {
  const StaffPage({super.key});

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> with HomeTabReselect {
  @override
  int get homeTab => HomeProvider.staffTab;

  StaffTab _tab = StaffTab.dashboard;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(_tab));
  }

  void _select(StaffTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    _load(tab);
  }

  /// Loads a section the first time it is opened; later visits refresh
  /// quietly so the old data stays on screen.
  Future<void> _load(StaffTab tab, {bool force = false}) async {
    switch (tab) {
      case StaffTab.profile:
        final p = context.read<StaffProfileProvider>();
        await p.load(silent: !force && p.profile != null);
      case StaffTab.leave:
        final p = context.read<LeaveProvider>();
        await p.load(silent: !force && p.balances.isNotEmpty);
      case StaffTab.attendance:
        final p = context.read<AttendanceProvider>();
        await p.load(silent: !force && p.hasLoaded);
      case StaffTab.dashboard:
        final p = context.read<StaffDashboardProvider>();
        await p.load(silent: !force && p.hasLoaded);
    }
  }

  /// Reloads the open section. Its error view shows the reason only when
  /// it has nothing to show yet; otherwise the old data stays, so the
  /// reason is returned for a message.
  @override
  Future<String?> refreshTab() async {
    final tab = _tab;
    await _load(tab, force: true);
    if (!mounted) return null;
    switch (tab) {
      case StaffTab.profile:
        final p = context.read<StaffProfileProvider>();
        return p.profile != null ? p.error : null;
      case StaffTab.leave:
        final p = context.read<LeaveProvider>();
        return p.balances.isNotEmpty ? p.error : null;
      case StaffTab.attendance:
        final p = context.read<AttendanceProvider>();
        return p.hasLoaded ? p.error : null;
      case StaffTab.dashboard:
        final p = context.read<StaffDashboardProvider>();
        return p.hasLoaded ? p.error : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      key: refreshKey,
      color: AppColors.primary,
      onRefresh: handleRefresh,
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          const Text(AppStrings.hrManagement, style: AppTextStyles.overline),
          AppGap.h6,
          const Text(AppStrings.staffSection, style: AppTextStyles.pageTitle),
          AppGap.h4,
          const Text(AppStrings.staffSubtitle, style: AppTextStyles.bodyMuted),
          if (AppConfig.useStaffSampleData) ...[
            AppGap.h12,
            const AppSampleDataBanner(message: AppStrings.sampleDataBanner),
          ],
          AppGap.h16,
          StaffSectionTabs(selected: _tab, onSelected: _select),
          AppGap.h16,
          switch (_tab) {
            StaffTab.profile => const ProfileView(),
            StaffTab.leave => const LeaveView(),
            StaffTab.attendance => const AttendanceView(),
            StaffTab.dashboard => DashboardView(onOpenTab: _select),
          },
        ],
      ),
    );
  }
}
