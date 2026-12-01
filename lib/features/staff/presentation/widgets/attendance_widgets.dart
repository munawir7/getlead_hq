import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../domain/entities/attendance_record_entity.dart';
import '../../domain/entities/today_attendance_entity.dart';
import 'period_selectors.dart';

extension AttendanceStatusX on AttendanceStatus {
  String get label => switch (this) {
    AttendanceStatus.present => AppStrings.present,
    AttendanceStatus.absent => AppStrings.absent,
    AttendanceStatus.leave => AppStrings.leave,
    AttendanceStatus.halfDay => AppStrings.halfDay,
  };

  Color get color => switch (this) {
    AttendanceStatus.present => AppColors.present,
    AttendanceStatus.absent => AppColors.absent,
    AttendanceStatus.leave => AppColors.onLeave,
    AttendanceStatus.halfDay => AppColors.halfDay,
  };

  /// "Marked present today", shown when the day is already marked.
  String get markedTodayText => switch (this) {
    AttendanceStatus.present => AppStrings.markedPresentToday,
    AttendanceStatus.halfDay => AppStrings.markedHalfDayToday,
    AttendanceStatus.absent => AppStrings.markedAbsentToday,
    AttendanceStatus.leave => AppStrings.onLeaveToday,
  };
}

/// Today's date with Check In / Check Out. The next possible action is the
/// filled button; the other one is disabled.
///
/// When the day is already marked without a check in time (by HR or the
/// attendance device), the buttons are replaced by "Marked present today":
/// the server would refuse a check in anyway.
class TodayAttendanceCard extends StatelessWidget {
  final TodayAttendanceEntity today;
  final bool isMarking;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;

  const TodayAttendanceCard({
    super.key,
    required this.today,
    required this.isMarking,
    required this.onCheckIn,
    required this.onCheckOut,
  });

  @override
  Widget build(BuildContext context) {
    final checkIn = today.checkIn;
    final checkOut = today.checkOut;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.todaysAttendance,
            style: AppTextStyles.sectionTitle,
          ),
          AppGap.h8,
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.textMuted,
              ),
              AppGap.w8,
              Expanded(
                child: Text(
                  formatFullDate(today.date),
                  style: AppTextStyles.bodyMuted,
                ),
              ),
            ],
          ),
          AppGap.h16,
          if (today.isMarkedWithoutCheckIn)
            _MarkedToday(status: today.status!)
          else
            Row(
              children: [
                Expanded(
                  child: today.canCheckIn
                      ? AppButton(
                          expanded: false,
                          label: AppStrings.checkIn,
                          trailingIcon: Icons.login,
                          backgroundColor: AppColors.checkIn,
                          isLoading: isMarking,
                          onPressed: onCheckIn,
                        )
                      : const AppSecondaryButton(
                          label: AppStrings.checkIn,
                          leadingIcon: Icons.login,
                          onPressed: null,
                        ),
                ),
                AppGap.w8,
                Expanded(
                  child: today.canCheckOut
                      ? AppButton(
                          expanded: false,
                          label: AppStrings.checkOut,
                          trailingIcon: Icons.logout,
                          backgroundColor: AppColors.primary,
                          isLoading: isMarking,
                          onPressed: onCheckOut,
                        )
                      : const AppSecondaryButton(
                          label: AppStrings.checkOut,
                          leadingIcon: Icons.logout,
                          onPressed: null,
                        ),
                ),
              ],
            ),
          if (checkIn != null) ...[
            AppGap.h12,
            _TimeLine(
              icon: Icons.login,
              color: AppColors.checkIn,
              text: '${AppStrings.checkedInAt} ${formatClock(checkIn)}',
            ),
          ],
          if (checkOut != null) ...[
            AppGap.h6,
            _TimeLine(
              icon: Icons.logout,
              color: AppColors.primary,
              text:
                  '${AppStrings.checkedOutAt} ${formatClock(checkOut)}'
                  '${checkIn != null ? '  ·  ${formatDuration(checkOut.difference(checkIn))}' : ''}',
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeLine extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _TimeLine({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        AppGap.w8,
        Expanded(child: Text(text, style: AppTextStyles.rowTitle)),
      ],
    );
  }
}

/// Big number + label ("20  Working Days").
class AttendanceStatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const AttendanceStatTile({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: AppTextStyles.statValue.copyWith(color: color)),
          AppGap.h4,
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}

/// Month grid with a coloured circle for each day that has a record.
class AttendanceCalendar extends StatelessWidget {
  static const List<String> _weekdays = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  final DateTime month;
  final Map<int, AttendanceStatus> statusByDay;
  final bool canGoNext;
  final bool isLoading;
  final String? error;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const AttendanceCalendar({
    super.key,
    required this.month,
    required this.statusByDay,
    required this.canGoNext,
    required this.isLoading,
    required this.error,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final monthError = error;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.attendanceCalendar,
            style: AppTextStyles.sectionTitle,
          ),
          AppGap.h12,
          MonthNavigator(
            label: formatMonthYear(month),
            onPrevious: isLoading ? null : onPrevious,
            onNext: canGoNext && !isLoading ? onNext : null,
          ),
          AppGap.h16,
          Row(
            children: [
              for (final day in _weekdays)
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.tileLabel.copyWith(
                      letterSpacing: 0,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          AppGap.h8,
          if (monthError != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(monthError, style: AppTextStyles.bodyMuted),
              ),
            )
          else
            Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  opacity: isLoading ? 0.3 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: _buildGrid(),
                ),
                if (isLoading) const AppLoader(),
              ],
            ),
          const Divider(color: AppColors.border, height: 24),
          const AttendanceLegend(),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final firstWeekday =
        DateTime(month.year, month.month, 1).weekday % 7; // Sun = 0
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cellCount = ((firstWeekday + daysInMonth) / 7).ceil() * 7;
    final now = DateTime.now();

    final rows = <Widget>[];
    for (var start = 0; start < cellCount; start += 7) {
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              for (var i = start; i < start + 7; i++)
                Expanded(child: _cell(i - firstWeekday + 1, daysInMonth, now)),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _cell(int day, int daysInMonth, DateTime now) {
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: AppSizes.calendarDay);
    }

    final status = statusByDay[day];
    final isToday = isSameDay(DateTime(month.year, month.month, day), now);

    return Center(
      child: Container(
        width: AppSizes.calendarDay,
        height: AppSizes.calendarDay,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: status?.color,
          shape: BoxShape.circle,
          border: isToday ? Border.all(color: AppColors.today, width: 2) : null,
        ),
        child: Text(
          '$day',
          style: AppTextStyles.rowTitle.copyWith(
            fontSize: 14,
            color: status != null
                ? AppColors.white
                : (isToday ? AppColors.today : AppColors.dark),
            fontWeight: status != null || isToday
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class AttendanceLegend extends StatelessWidget {
  const AttendanceLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final status in AttendanceStatus.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.legendDot,
                height: AppSizes.legendDot,
                decoration: BoxDecoration(
                  color: status.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(status.label, style: AppTextStyles.bodyMuted),
            ],
          ),
      ],
    );
  }
}

class AttendanceStatusBadge extends StatelessWidget {
  final AttendanceStatus status;

  const AttendanceStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      AttendanceStatus.present => const AppBadge(
        label: AppStrings.present,
        background: AppColors.completedBg,
        border: AppColors.completedBorder,
        textColor: AppColors.completedText,
      ),
      AttendanceStatus.absent => const AppBadge(
        label: AppStrings.absent,
        background: AppColors.overdueBg,
        border: AppColors.overdueBorder,
        textColor: AppColors.overdueText,
      ),
      AttendanceStatus.leave => const AppBadge(
        label: AppStrings.leave,
        background: AppColors.dueTodayBg,
        border: AppColors.dueTodayBorder,
        textColor: AppColors.dueTodayText,
      ),
      AttendanceStatus.halfDay => const AppBadge(
        label: AppStrings.halfDay,
        background: AppColors.orangeBg,
        border: AppColors.orangeBg,
        textColor: AppColors.orangeText,
      ),
    };
  }
}

/// Mobile card version of one row in the web "Attendance History" table.
class AttendanceHistoryRow extends StatelessWidget {
  final AttendanceRecordEntity record;

  const AttendanceHistoryRow({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final checkIn = record.checkIn;
    final checkOut = record.checkOut;
    final worked = record.worked;
    final times =
        '${AppStrings.inLabel} ${checkIn == null ? AppStrings.noTime : formatClock(checkIn)}'
        '  ·  ${AppStrings.outLabel} ${checkOut == null ? AppStrings.noTime : formatClock(checkOut)}'
        '${worked == null ? '' : '  ·  ${formatDuration(worked)}'}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatShortDate(record.date),
                  style: AppTextStyles.rowTitle,
                ),
                AppGap.h4,
                Text(times, style: AppTextStyles.taskMeta),
                if (record.remarks != null) ...[
                  AppGap.h4,
                  Text(
                    record.remarks!,
                    style: AppTextStyles.taskMeta.copyWith(
                      color: AppColors.amber,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          AppGap.w8,
          AttendanceStatusBadge(status: record.status),
        ],
      ),
    );
  }
}

/// "✓ Marked present today / Recorded by HR. No check in needed."
class _MarkedToday extends StatelessWidget {
  final AttendanceStatus status;

  const _MarkedToday({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              status == AttendanceStatus.absent
                  ? Icons.close_rounded
                  : Icons.check_rounded,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.markedTodayText,
                  style: AppTextStyles.rowTitle.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppGap.h4,
                const Text(
                  AppStrings.markedByHr,
                  style: AppTextStyles.taskMeta,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
