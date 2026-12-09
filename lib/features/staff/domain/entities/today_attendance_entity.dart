import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';

/// Today's check in / check out state.
class TodayAttendanceEntity {
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;

  /// Today's status if the day is already marked (for example by HR or the
  /// attendance device), else null.
  final AttendanceStatus? status;

  const TodayAttendanceEntity({
    required this.date,
    required this.checkIn,
    required this.checkOut,
    this.status,
  });

  /// Marked (present, half day, leave...) without a check in time, so there
  /// is nothing to check in or out: the server refuses it.
  bool get isMarkedWithoutCheckIn => status != null && checkIn == null;

  bool get canCheckIn => checkIn == null && status == null;
  bool get canCheckOut => checkIn != null && checkOut == null;
  bool get isComplete => checkIn != null && checkOut != null;
}

/// Check in / out was accepted by the server, but today's row could not be
/// read again afterwards (for example the connection dropped). It is still
/// a success: the screen shows the time it was marked until the next
/// refresh brings the server's time.
class AttendanceMarkedNotReloaded implements Exception {
  const AttendanceMarkedNotReloaded();
}
