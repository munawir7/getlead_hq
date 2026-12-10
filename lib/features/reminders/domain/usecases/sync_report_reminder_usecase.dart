import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_daily_report.dart';
import 'package:getlead_hq/features/reminders/domain/reminder_settings_repository.dart';
import 'package:getlead_hq/features/reminders/domain/report_reminder_scheduler.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';

enum ReminderState {
  /// Reminder set for today's reminder time.
  scheduled,

  /// Not checked in today: no reminder.
  notCheckedIn,

  /// Today's report is already submitted: no reminder.
  reportDone,

  /// The reminder time has already passed today.
  tooLate,
}

/// Decides whether today's "submit your daily report" reminder is needed,
/// at the staff member's chosen time (default 5:30 PM): only when I checked in (or am marked present) today and have not
/// submitted today's report yet. Run it again whenever that may change
/// (app opened, check in, report submitted).
class SyncReportReminderUseCase {
  final GetTodayAttendanceUseCase getToday;
  final GetMyDailyReportUseCase getMyReport;
  final ReportReminderScheduler scheduler;
  final ReminderSettingsRepository settings;
  final DateTime Function() _now;

  SyncReportReminderUseCase(
    this.getToday,
    this.getMyReport,
    this.scheduler,
    this.settings, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  Future<ReminderState> call() async {
    final now = _now();
    final time = await settings.readTime();
    final at = time.on(now);
    if (!now.isBefore(at)) {
      await scheduler.cancel();
      return ReminderState.tooLate;
    }

    final today = await getToday();
    final workedToday =
        today.checkIn != null ||
        today.status == AttendanceStatus.present ||
        today.status == AttendanceStatus.halfDay;
    if (!workedToday) {
      await scheduler.cancel();
      return ReminderState.notCheckedIn;
    }

    final report = await getMyReport(toApiDate(now));
    if (report != null) {
      await scheduler.cancel();
      return ReminderState.reportDone;
    }

    await scheduler.schedule(at, beforeCutoff: time.isBeforeCutoff);
    return ReminderState.scheduled;
  }
}
