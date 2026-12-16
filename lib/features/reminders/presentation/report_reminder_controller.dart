import 'package:flutter/widgets.dart';
import 'package:getlead_hq/features/reminders/domain/entities/reminder_time.dart';
import 'package:getlead_hq/features/reminders/domain/reminder_settings_repository.dart';
import 'package:getlead_hq/features/reminders/domain/report_reminder_scheduler.dart';
import 'package:getlead_hq/features/reminders/domain/usecases/sync_report_reminder_usecase.dart';
import 'package:provider/provider.dart';

/// Keeps the daily report reminder up to date. Lives for one login session:
/// when the session ends (logout or expired login) the reminder is removed,
/// so the next person on this phone is not reminded about another person's
/// report.
class ReportReminderController {
  final SyncReportReminderUseCase _sync;
  final ReportReminderScheduler _scheduler;
  final ReminderSettingsRepository _settings;
  bool _launchChecked = false;

  ReportReminderController(this._sync, this._scheduler, this._settings);

  /// The staff member's reminder time (default 5:30 PM).
  Future<ReminderTime> readTime() => _settings.readTime();

  /// Saves a new reminder time and sets today's reminder for it.
  /// Returns false (and keeps the old time) for a time
  /// outside 12:00 PM - 6:30 PM.
  Future<bool> setTime(ReminderTime time) async {
    if (!time.isAllowed) return false;
    await _settings.saveTime(time);
    await sync();
    return true;
  }

  /// The controller, or null where it is not provided (screens in tests).
  static ReportReminderController? maybeOf(BuildContext context) {
    try {
      return context.read<ReportReminderController>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// Sets or removes today's reminder. Never throws: a reminder must not
  /// break the screen that asked for it (when offline, the last decision
  /// stays until the next sync).
  Future<ReminderState?> sync() async {
    try {
      return await _sync();
    } catch (_) {
      return null;
    }
  }

  /// True once, if the app was opened by tapping the reminder.
  Future<bool> openedFromReminder() async {
    if (_launchChecked) return false;
    _launchChecked = true;
    try {
      return await _scheduler.wasLaunchedByReminder();
    } catch (_) {
      return false;
    }
  }

  /// Removes the reminder (end of session).
  Future<void> cancel() async {
    try {
      await _scheduler.cancel();
    } catch (_) {
      // No notifications on this platform: nothing to remove.
    }
  }
}
