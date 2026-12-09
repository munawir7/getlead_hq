import 'package:getlead_hq/features/staff/domain/repositories/attendance_repository.dart';
import 'package:getlead_hq/features/staff/domain/repositories/staff_repository.dart';

/// Days present per month for the "Attendance" chart.
class GetYearlyAttendanceUseCase {
  final AttendanceRepository repository;

  const GetYearlyAttendanceUseCase(this.repository);

  Future<List<int>> call(int year) => repository.getYearlyPresentDays(year);
}

/// Approved leave days per month for the "Leave" chart.
class GetYearlyLeaveUseCase {
  final StaffRepository repository;

  const GetYearlyLeaveUseCase(this.repository);

  Future<List<int>> call(int year) => repository.getYearlyLeaveDays(year);
}
