/// The time of day the daily report reminder goes off. Always set: staff
/// can change it but not remove it (default 5:30 PM). It must be between
/// 12:00 PM and 6:30 PM, when the portal stops accepting reports.
class ReminderTime {
  final int hour;
  final int minute;

  const ReminderTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// Used until the staff member picks their own time.
  static const ReminderTime defaultTime = ReminderTime(17, 30);

  /// The earliest reminder time: 12:00 PM (noon).
  static const ReminderTime earliest = ReminderTime(12, 0);

  /// The portal stops accepting reports at 6:30 PM: the latest reminder time.
  static const ReminderTime portalCutoff = ReminderTime(18, 30);

  int get _minutes => hour * 60 + minute;

  /// This time on [day]'s date.
  DateTime on(DateTime day) => DateTime(day.year, day.month, day.day, hour, minute);

  /// True from 12:00 PM to 6:30 PM (other times cannot be chosen).
  bool get isAllowed => _minutes >= earliest._minutes && _minutes <= portalCutoff._minutes;

  /// True when the reminder goes off before the portal closes, so the
  /// notification can say "not accepted after 6:30 PM".
  bool get isBeforeCutoff => _minutes < portalCutoff._minutes;

  /// "17:30" (how it is saved on the phone).
  String toStorage() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// Reads a saved "17:30"; anything unreadable or outside 12:00 PM - 6:30 PM gives
  /// [defaultTime].
  static ReminderTime fromStorage(String? value) {
    final parts = value?.split(':');
    if (parts == null || parts.length != 2) return defaultTime;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return defaultTime;
    }
    final time = ReminderTime(hour, minute);
    return time.isAllowed ? time : defaultTime;
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}
