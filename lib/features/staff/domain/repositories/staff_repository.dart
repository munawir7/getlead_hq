import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';

/// HR self-service data for the logged-in staff member.
abstract class StaffRepository {
  Future<StaffProfileEntity> getMyProfile();

  Future<List<LeaveBalanceEntity>> getLeaveBalances();

  /// Newest first.
  Future<List<LeaveRequestEntity>> getLeaveRequests();

  /// Approved leave days in each month of [year] (12 values, January first).
  Future<List<int>> getYearlyLeaveDays(int year);

  /// "Change Password" on the web: sets a new 4-digit login PIN.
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
