import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/navigation/navigation.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_dashboard_provider.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/period_selectors.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_charts.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_section_tabs.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_skeletons.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_tiles.dart';
import 'package:provider/provider.dart';

class DashboardView extends StatelessWidget {
  /// Switches the Staff Section to another tab (used by quick actions).
  final ValueChanged<StaffTab> onOpenTab;

  const DashboardView({super.key, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StaffDashboardProvider>();

    if (!provider.hasLoaded) {
      final error = provider.error;
      if (error != null) return AppErrorView(message: error, onRetry: provider.load);
      return const StaffSkeleton(StaffSkeletonLayout.dashboard);
    }

    final summary = provider.summary;
    final read = context.read<StaffDashboardProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTwoColumnGrid(
          children: [
            _StatCard(
              icon: Icons.schedule,
              color: AppColors.blueText,
              background: AppColors.blueBg,
              label: AppStrings.daysPresent,
              value: '${summary?.present ?? 0}',
              suffix: '/${summary?.workingDays ?? 0}',
            ),
            _StatCard(
              icon: Icons.event_available_outlined,
              color: AppColors.greenText,
              background: AppColors.greenBg,
              label: AppStrings.leaveBalance,
              value: '${provider.leaveUsed}',
              suffix: '/${provider.leaveTotal}',
            ),
            _StatCard(
              icon: Icons.timer_outlined,
              color: AppColors.orangeText,
              background: AppColors.orangeBg,
              label: AppStrings.hoursThisMonth,
              value: '${summary?.totalWorked.inHours ?? 0}',
              suffix: 'h',
            ),
            _StatCard(
              icon: Icons.description_outlined,
              color: AppColors.primary,
              background: AppColors.overdueBg,
              label: AppStrings.pendingRequests,
              value: '${provider.pendingRequests}',
            ),
          ],
        ),
        AppGap.h16,
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(AppStrings.quickActions, style: AppTextStyles.sectionTitle),
              AppGap.h16,
              AppButton(
                expanded: false,
                label: AppStrings.markAttendance,
                trailingIcon: Icons.how_to_reg_outlined,
                backgroundColor: AppColors.primary,
                onPressed: () => onOpenTab(StaffTab.attendance),
              ),
              AppGap.h12,
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StaffQuickAction(
                        icon: Icons.event_note_outlined,
                        label: AppStrings.applyForLeave,
                        // Opens the form straight away; after a request is
                        // sent, the Leave section shows it in the list.
                        onTap: () async {
                          if (await AppNavigation.openApplyLeave(context)) {
                            onOpenTab(StaffTab.leave);
                          }
                        },
                      ),
                    ),
                    AppGap.w8,
                    Expanded(
                      child: StaffQuickAction(
                        icon: Icons.bar_chart_rounded,
                        label: AppStrings.viewAttendance,
                        onTap: () => onOpenTab(StaffTab.attendance),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AppGap.h16,
        ChartCard(
          title: AppStrings.workingHours,
          isLoading: provider.isLoadingHours,
          subHeader: MonthNavigator(
            label: formatMonthYear(provider.hoursMonth),
            onPrevious: provider.isLoadingHours ? null : () => read.changeHoursMonth(-1),
            onNext: provider.canGoNextHoursMonth && !provider.isLoadingHours
                ? () => read.changeHoursMonth(1)
                : null,
          ),
          chart: WorkingHoursChart(month: provider.hoursMonth, dailyHours: provider.dailyHours),
        ),
        AppGap.h16,
        ChartCard(
          title: AppStrings.attendance,
          isLoading: provider.isLoadingAttendanceYear,
          trailing: YearSelector(
            year: provider.attendanceYear,
            years: provider.availableYears,
            onChanged: read.setAttendanceYear,
          ),
          chart: MonthlyAttendanceChart(values: provider.monthlyPresent),
        ),
        AppGap.h16,
        ChartCard(
          title: AppStrings.leave,
          isLoading: provider.isLoadingLeaveYear,
          trailing: YearSelector(
            year: provider.leaveYear,
            years: provider.availableYears,
            onChanged: read.setLeaveYear,
          ),
          chart: MonthlyLeaveChart(values: provider.monthlyLeave),
        ),
      ],
    );
  }
}

/// Icon + label on top, big number with a muted suffix below ("22/21").
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String label;
  final String value;
  final String? suffix;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.label,
    required this.value,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final end = suffix;

    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconChip(icon: icon, color: color, background: background),
              AppGap.w8,
              Expanded(
                child: Text(label, style: AppTextStyles.bodyMuted.copyWith(color: AppColors.dark)),
              ),
            ],
          ),
          AppGap.h12,
          Text.rich(
            TextSpan(
              text: value,
              style: AppTextStyles.statValue,
              children: [if (end != null) TextSpan(text: end, style: AppTextStyles.statTotal)],
            ),
          ),
        ],
      ),
    );
  }
}
