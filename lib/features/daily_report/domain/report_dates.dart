/// Which days a daily report can be submitted for.
///
/// A rolling window of the last 7 days: today and the 6 days before it, so
/// a missed report can still be sent, but not an old one. Future days are
/// not allowed. The report is saved on the chosen `date` (agreed with the
/// backend).
abstract final class ReportDates {
  /// How many days the window covers, today included.
  static const int windowDays = 7;

  /// The earliest day the date picker offers: 6 days before today.
  static DateTime earliest(DateTime now) =>
      DateTime(now.year, now.month, now.day - (windowDays - 1));

  /// The latest day: today.
  static DateTime latest(DateTime now) => DateTime(now.year, now.month, now.day);

  /// The day selected when the page opens: today.
  static DateTime initial(DateTime now) => latest(now);

  /// True when [day] is inside the window (time of day ignored).
  static bool isAllowed(DateTime day, DateTime now) {
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(earliest(now)) && !d.isAfter(latest(now));
  }
}
