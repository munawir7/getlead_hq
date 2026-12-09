import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';

/// Source of HR Staff Section data.
///
/// [StaffApiDatasource] (live API, connected part by part) and
/// [StaffSampleDatasource] (sample data) implement this.
abstract class StaffDatasource {
  Future<StaffProfileEntity> getMyProfile();

  Future<List<LeaveBalanceEntity>> getLeaveBalances();

  Future<List<LeaveRequestEntity>> getLeaveRequests();

  Future<List<int>> getYearlyLeaveDays(int year);

  Future<void> changePin({required String newPin});

  Future<void> applyLeave({
    required String leaveType,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  });

  /// Cancels one of my pending leave requests.
  Future<void> cancelLeave(int id);
}
