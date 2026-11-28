enum LeaveStatus { pending, approved, rejected }

class LeaveRequestEntity {
  final int id;
  final String leaveType;
  final String leaveLabel;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;
  final LeaveStatus status;

  const LeaveRequestEntity({
    required this.id,
    required this.leaveType,
    required this.leaveLabel,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.status,
  });

  /// Inclusive day count (from and to are both leave days).
  int get days => leaveDaysBetween(fromDate, toDate);
}

/// Inclusive number of days between two dates, ignoring the time of day.
int leaveDaysBetween(DateTime from, DateTime to) {
  final start = DateTime(from.year, from.month, from.day);
  final end = DateTime(to.year, to.month, to.day);
  return end.difference(start).inDays + 1;
}
