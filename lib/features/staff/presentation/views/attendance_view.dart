import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_compact_dropdown.dart';
import 'package:getlead_hq/core/widgets/app_dialog.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';
import 'package:getlead_hq/features/reminders/presentation/report_reminder_controller.dart';
import 'package:getlead_hq/features/staff/presentation/providers/attendance_provider.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/attendance_widgets.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_skeletons.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AttendanceView extends StatelessWidget {
  const AttendanceView({super.key});

  Future<void> _checkIn(BuildContext context) async {
    final provider = context.read<AttendanceProvider>();
    final reminder = ReportReminderController.maybeOf(context);
    final ok = await provider.checkIn();
    // Checked in: remind me this evening if the report is still missing.
    if (ok) reminder?.sync();
    if (context.mounted) {
      _showResult(context, ok, AppStrings.checkedInMessage, provider.actionError);
    }
  }

  Future<void> _checkOut(BuildContext context) async {
    final confirmed = await AppDialog.show(
      context,
      title: AppStrings.checkOutConfirmTitle,
      message: AppStrings.checkOutConfirmBody,
      confirmText: AppStrings.checkOut,
      cancelText: AppStrings.cancel,
    );
    if (confirmed != true || !context.mounted) return;

    final provider = context.read<AttendanceProvider>();
    final ok = await provider.checkOut();
    if (context.mounted) {
      _showResult(context, ok, AppStrings.checkedOutMessage, provider.actionError);
    }
  }

  void _showResult(BuildContext context, bool ok, String success, String? error) {
    AppSnackBar.show(context, ok ? success : (error ?? AppStrings.unknowError), isError: !ok);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceProvider>();
    final today = provider.today;
    final summary = provider.summary;

    if (!provider.hasLoaded) {
      final error = provider.error;
      if (error != null) return AppErrorView(message: error, onRetry: provider.load);
      return const StaffSkeleton(StaffSkeletonLayout.attendance);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TodayAttendanceCard(
          today: today!,
          isMarking: provider.isMarking,
          onCheckIn: () => _checkIn(context),
          onCheckOut: () => _checkOut(context),
        ),
        AppGap.h16,
        if (summary != null)
          AppTwoColumnGrid(
            children: [
              AttendanceStatTile(
                value: '${summary.workingDays}',
                label: AppStrings.workingDays,
                color: AppColors.dark,
              ),
              AttendanceStatTile(
                value: '${summary.present}',
                label: AppStrings.present,
                color: AppColors.checkIn,
              ),
              AttendanceStatTile(
                value: '${summary.absent}',
                label: AppStrings.absent,
                color: AppColors.absent,
              ),
              AttendanceStatTile(
                value: formatDuration(summary.totalWorked),
                label: AppStrings.totalHours,
                color: AppColors.today,
              ),
            ],
          ),
        AppGap.h16,
        AttendanceCalendar(
          month: provider.selectedMonth,
          statusByDay: provider.statusByDay,
          canGoNext: provider.canGoNext,
          isLoading: provider.isLoadingMonth,
          error: provider.monthError,
          onPrevious: () => context.read<AttendanceProvider>().changeMonth(-1),
          onNext: () => context.read<AttendanceProvider>().changeMonth(1),
        ),
        AppGap.h16,
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(AppStrings.attendanceHistory, style: AppTextStyles.sectionTitle),
              AppGap.h12,
              // Own Month / Year dropdowns, like the web.
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: AppCompactDropdown<int>(
                      value: provider.historyMonth.month,
                      options: _monthNames,
                      onChanged: context.read<AttendanceProvider>().setHistoryMonth,
                    ),
                  ),
                  AppGap.w8,
                  Expanded(
                    flex: 2,
                    child: AppCompactDropdown<int>(
                      value: provider.historyMonth.year,
                      options: {for (final y in provider.historyYears) y: '$y'},
                      onChanged: context.read<AttendanceProvider>().setHistoryYear,
                    ),
                  ),
                ],
              ),
              AppGap.h16,
              _historyBody(context, provider),
            ],
          ),
        ),
      ],
    );
  }

  /// January … December for the month dropdown.
  static final Map<int, String> _monthNames = {
    for (var m = 1; m <= 12; m++) m: DateFormat('MMMM').format(DateTime(2000, m)),
  };

  Widget _historyBody(BuildContext context, AttendanceProvider provider) {
    if (provider.isLoadingHistory) {
      return AppShimmer(
        child: Column(
          children: [
            for (var i = 0; i < 3; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.s14),
                child: AppSkeletonListTile(),
              ),
          ],
        ),
      );
    }
    final error = provider.historyError;
    if (error != null) {
      return AppErrorView(message: error, onRetry: () => context.read<AttendanceProvider>().load());
    }
    final records = provider.historyRecords;
    if (records.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Center(child: Text(AppStrings.noAttendance, style: AppTextStyles.bodyMuted)),
      );
    }
    return Column(
      children: [
        for (final record in records)
          AttendanceHistoryRow(key: ValueKey(record.date), record: record),
      ],
    );
  }
}
