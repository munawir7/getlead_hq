import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';

abstract class AttendanceRepository {
  Future<TodayAttendanceEntity> getToday();

  /// Records for one month, newest first.
  Future<List<AttendanceRecordEntity>> getMonthRecords({required int year, required int month});

  Future<AttendanceSummaryEntity> getMonthSummary({required int year, required int month});

  /// Days present in each month of [year] (12 values, January first).
  Future<List<int>> getYearlyPresentDays(int year);

  Future<TodayAttendanceEntity> checkIn();

  Future<TodayAttendanceEntity> checkOut();
}
