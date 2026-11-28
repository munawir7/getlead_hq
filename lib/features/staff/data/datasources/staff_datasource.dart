import '../../domain/entities/leave_balance_entity.dart';
import '../../domain/entities/leave_request_entity.dart';
import '../../domain/entities/staff_profile_entity.dart';

/// Source of HR Staff Section data.
///
/// Today only [StaffSampleDatasource] implements this. When the HR API is
/// known, add `StaffApiDatasource` (Dio + safeApiCall + models with
/// fromJson that extend the entities) and switch it in main.dart.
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
}
