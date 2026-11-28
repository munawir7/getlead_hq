enum AttendanceStatus { present, absent, leave, halfDay }

/// One day of attendance.
class AttendanceRecordEntity {
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final AttendanceStatus status;

  const AttendanceRecordEntity({
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
  });

  /// Worked time, or null until both check in and check out exist.
  Duration? get worked {
    final inTime = checkIn;
    final outTime = checkOut;
    if (inTime == null || outTime == null || outTime.isBefore(inTime)) return null;
    return outTime.difference(inTime);
  }
}
