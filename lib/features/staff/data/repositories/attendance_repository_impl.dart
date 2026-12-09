import 'package:getlead_hq/features/staff/data/datasources/attendance_datasource.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceDatasource datasource;

  const AttendanceRepositoryImpl(this.datasource);

  @override
  Future<TodayAttendanceEntity> getToday() => datasource.getToday();

  @override
  Future<List<AttendanceRecordEntity>> getMonthRecords({
    required int year,
    required int month,
  }) async {
    final records = [...await datasource.getMonthRecords(year: year, month: month)];
    records.sort((a, b) => b.date.compareTo(a.date));
    return records;
  }

  @override
  Future<AttendanceSummaryEntity> getMonthSummary({required int year, required int month}) =>
      datasource.getMonthSummary(year: year, month: month);

  @override
  Future<List<int>> getYearlyPresentDays(int year) => datasource.getYearlyPresentDays(year);

  @override
  Future<TodayAttendanceEntity> checkIn() => datasource.checkIn();

  @override
  Future<TodayAttendanceEntity> checkOut() => datasource.checkOut();
}
