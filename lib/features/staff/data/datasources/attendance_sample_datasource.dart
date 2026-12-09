import 'package:getlead_hq/features/staff/data/datasources/attendance_datasource.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';

/// Temporary in-memory attendance so the screen can be built and tested
/// before the HR API is connected. Weekdays are "present" 09:30–18:30,
/// with an occasional absent day so every calendar colour is visible.
/// Do not ship with this enabled.
class AttendanceSampleDatasource implements AttendanceDatasource {
  static const Duration _latency = Duration(milliseconds: 400);

  /// Injectable clock so tests can control "today".
  final DateTime Function() _now;

  DateTime? _todayCheckIn;
  DateTime? _todayCheckOut;

  AttendanceSampleDatasource({DateTime Function()? now}) : _now = now ?? DateTime.now;

  DateTime get _today {
    final now = _now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Future<TodayAttendanceEntity> getToday() async {
    await Future.delayed(_latency);
    return _todayState();
  }

  @override
  Future<TodayAttendanceEntity> checkIn() async {
    await Future.delayed(_latency);
    _todayCheckIn = _now();
    return _todayState();
  }

  @override
  Future<TodayAttendanceEntity> checkOut() async {
    await Future.delayed(_latency);
    _todayCheckOut = _now();
    return _todayState();
  }

  @override
  Future<List<AttendanceRecordEntity>> getMonthRecords({
    required int year,
    required int month,
  }) async {
    await Future.delayed(_latency);
    return _records(year, month);
  }

  @override
  Future<AttendanceSummaryEntity> getMonthSummary({required int year, required int month}) async {
    await Future.delayed(_latency);
    final records = _records(year, month);
    return AttendanceSummaryEntity(
      workingDays: _workingDaysSoFar(year, month),
      present: records
          .where(
            (r) => r.status == AttendanceStatus.present || r.status == AttendanceStatus.halfDay,
          )
          .length,
      absent: records.where((r) => r.status == AttendanceStatus.absent).length,
      totalWorked: records.fold(Duration.zero, (sum, r) => sum + (r.worked ?? Duration.zero)),
    );
  }

  @override
  Future<List<int>> getYearlyPresentDays(int year) async {
    await Future.delayed(_latency);
    return [
      for (var month = 1; month <= 12; month++)
        _records(year, month)
            .where(
              (r) => r.status == AttendanceStatus.present || r.status == AttendanceStatus.halfDay,
            )
            .length,
    ];
  }

  TodayAttendanceEntity _todayState() =>
      TodayAttendanceEntity(date: _today, checkIn: _todayCheckIn, checkOut: _todayCheckOut);

  List<AttendanceRecordEntity> _records(int year, int month) {
    final today = _today;
    final records = <AttendanceRecordEntity>[];

    final daysInMonth = DateTime(year, month + 1, 0).day;
    for (var d = 1; d <= daysInMonth; d++) {
      final day = DateTime(year, month, d);
      if (day.isAfter(today)) break;

      // Today is recorded as soon as the user checks in, even on a weekend.
      if (day == today) {
        if (_todayCheckIn != null) {
          records.add(
            AttendanceRecordEntity(
              date: day,
              checkIn: _todayCheckIn,
              checkOut: _todayCheckOut,
              status: AttendanceStatus.present,
            ),
          );
        }
        continue;
      }
      if (_isWeekend(day)) continue;

      final isAbsent = day.day % 11 == 0;
      records.add(
        AttendanceRecordEntity(
          date: day,
          checkIn: isAbsent ? null : day.add(const Duration(hours: 9, minutes: 30)),
          checkOut: isAbsent ? null : day.add(const Duration(hours: 18, minutes: 30)),
          status: isAbsent ? AttendanceStatus.absent : AttendanceStatus.present,
        ),
      );
    }
    return records;
  }

  int _workingDaysSoFar(int year, int month) =>
      _weekdays(year, month).where((d) => !d.isAfter(_today)).length;

  static bool _isWeekend(DateTime date) =>
      date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;

  Iterable<DateTime> _weekdays(int year, int month) sync* {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(year, month, d);
      if (!_isWeekend(date)) yield date;
    }
  }
}
