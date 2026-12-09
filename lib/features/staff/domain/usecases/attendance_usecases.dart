import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/attendance_repository.dart';

class AttendanceMonth {
  final int year;
  final int month;
  final List<AttendanceRecordEntity> records;
  final AttendanceSummaryEntity summary;

  const AttendanceMonth({
    required this.year,
    required this.month,
    required this.records,
    required this.summary,
  });

  /// Hours worked per day of the month (days without times are left out).
  Map<int, double> get hoursByDay => {
    for (final r in records)
      if (r.worked != null) r.date.day: r.worked!.inMinutes / 60,
  };
}

class GetTodayAttendanceUseCase {
  final AttendanceRepository repository;

  const GetTodayAttendanceUseCase(this.repository);

  Future<TodayAttendanceEntity> call() => repository.getToday();
}

/// Loads a month's records and summary together (in parallel).
class GetAttendanceMonthUseCase {
  final AttendanceRepository repository;

  const GetAttendanceMonthUseCase(this.repository);

  Future<AttendanceMonth> call({required int year, required int month}) async {
    final results = await Future.wait([
      repository.getMonthRecords(year: year, month: month),
      repository.getMonthSummary(year: year, month: month),
    ]);
    return AttendanceMonth(
      year: year,
      month: month,
      records: results[0] as List<AttendanceRecordEntity>,
      summary: results[1] as AttendanceSummaryEntity,
    );
  }
}

/// Rule: only one check in per day.
class CheckInUseCase {
  final AttendanceRepository repository;

  const CheckInUseCase(this.repository);

  Future<TodayAttendanceEntity> call(TodayAttendanceEntity? today) {
    if (today != null && !today.canCheckIn) {
      throw const AppException(AppStrings.alreadyCheckedIn);
    }
    return repository.checkIn();
  }
}

/// Rule: check out only after check in, and only once.
class CheckOutUseCase {
  final AttendanceRepository repository;

  const CheckOutUseCase(this.repository);

  Future<TodayAttendanceEntity> call(TodayAttendanceEntity? today) {
    if (today == null || today.checkIn == null) {
      throw const AppException(AppStrings.checkInFirst);
    }
    if (today.checkOut != null) {
      throw const AppException(AppStrings.alreadyCheckedOut);
    }
    return repository.checkOut();
  }
}
