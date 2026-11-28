/// Today's check in / check out state.
class TodayAttendanceEntity {
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;

  const TodayAttendanceEntity({
    required this.date,
    required this.checkIn,
    required this.checkOut,
  });

  bool get canCheckIn => checkIn == null;
  bool get canCheckOut => checkIn != null && checkOut == null;
  bool get isComplete => checkIn != null && checkOut != null;
}
