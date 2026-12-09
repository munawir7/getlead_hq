import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';

/// Source of attendance data.
///
/// Today only [AttendanceSampleDatasource] implements this. When the HR API
/// is known, add `AttendanceApiDatasource` (Dio + safeApiCall + models) and
/// switch it in main.dart.
abstract class AttendanceDatasource {
  Future<TodayAttendanceEntity> getToday();

  Future<List<AttendanceRecordEntity>> getMonthRecords({required int year, required int month});

  Future<AttendanceSummaryEntity> getMonthSummary({required int year, required int month});

  Future<List<int>> getYearlyPresentDays(int year);

  Future<TodayAttendanceEntity> checkIn();

  Future<TodayAttendanceEntity> checkOut();
}
