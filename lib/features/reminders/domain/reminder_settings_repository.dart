import 'package:getlead_hq/features/reminders/domain/entities/reminder_time.dart';

/// Where the staff member's reminder time is kept (on the phone).
abstract class ReminderSettingsRepository {
  /// The chosen time, or [ReminderTime.defaultTime] if none was chosen.
  Future<ReminderTime> readTime();

  Future<void> saveTime(ReminderTime time);
}
