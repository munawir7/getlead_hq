/// Which days a leave request can be made for, as on the web.
abstract final class LeaveDates {
  /// How far back a "from" date can go (a leave already taken can still
  /// be recorded).
  static const int maxDaysBack = 30;

  /// The earliest "from" date.
  static DateTime earliestFrom(DateTime now) =>
      DateTime(now.year, now.month, now.day).subtract(const Duration(days: maxDaysBack));

  /// The latest date for either field: one year from today.
  static DateTime latest(DateTime now) => DateTime(now.year + 1, now.month, now.day);

  /// The "to" date to keep after the "from" date changes: cleared when it
  /// would now be before "from".
  static DateTime? keepToDate(DateTime? to, DateTime from) =>
      to != null && to.isBefore(from) ? null : to;
}
